-- Sift/PlayerMenu.lua
-- Adds a Block entry to player context menus (chat names, unit frames, guild
-- and community rosters), keyed by the player's GUID.

local _, NS = ...
local L = NS.L
local PlayerMenu = {}

-- UnitPopup menu names, tagged "MENU_UNIT_"..which by Blizzard. FRIEND and
-- FRIEND_OFFLINE are the chat-name menus. SELF, the BN_ menus and
-- COMMUNITIES_MEMBER are left out on purpose: none keys to a character GUID.
local MENU_WHICH = {
  "FRIEND",
  "FRIEND_OFFLINE",
  "CHAT_ROSTER",
  "GUILD",
  "GUILD_OFFLINE",
  "PLAYER",
  "PARTY",
  "RAID_PLAYER",
  "TARGET",
  "FOCUS",
  "ENEMY_PLAYER",
}

local ROSTER_WHICH = {
  "COMMUNITIES_GUILD_MEMBER",
  "COMMUNITIES_WOW_MEMBER",
}

local registered = false

local function IsSecret(value)
  if type(issecretvalue) ~= "function" then
    return false
  end

  local ok, result = pcall(issecretvalue, value)
  return ok and result == true
end

local function IsUsableString(value)
  if IsSecret(value) then
    return false
  end
  return type(value) == "string" and value ~= ""
end

-- A roster name can arrive as a Kstring, a client-rendered display token
-- rather than real text. It is never stored, used as a target key, or
-- remembered as a sender; the block itself is keyed by GUID.
local function IsDisplayToken(value)
  return string.find(value, "|K", 1, true) ~= nil
end

local function IsUsableName(value)
  return IsUsableString(value) and not IsDisplayToken(value)
end

-- Session-only by design; never move this into SavedVariables.
local rememberedTargets = {}

local function TargetKey(name, realm)
  if not IsUsableString(name) then
    return nil
  end
  return string.lower(name) .. "\031" .. string.lower(realm or "")
end

local function RememberTarget(guid, name, realm)
  local key = TargetKey(name, realm)
  if key and IsUsableString(guid) then
    rememberedTargets[key] = { guid = guid, name = name, realm = realm }
  end
end

local function RememberedTarget(name, realm)
  local key = TargetKey(name, realm)
  return key and rememberedTargets[key] or nil
end

local function NormalizeTarget(name, realm)
  if name and not realm then
    local baseName, nameRealm = string.match(name, "^([^%-]+)%-(.+)$")
    if baseName and nameRealm then
      return baseName, nameRealm
    end
  end
  return name, realm
end

local function Print(message)
  message = "|cff33ff99Sift|r " .. tostring(message)
  if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
    DEFAULT_CHAT_FRAME:AddMessage(message)
  else
    print(message)
  end
end

local function DevLog(message)
  if NS.DB and NS.DB.DevLog then
    NS.DB.DevLog(message)
  end
end

-- Chat-name menus carry no GUID, only the chat lineID; ChatScanner recorded the
-- sender GUID for that line, so the block keys to the real sender, not a name.
local function ResolveGUID(contextData)
  if IsUsableString(contextData.guid) then
    return contextData.guid
  end

  local unit = contextData.unit
  if IsUsableString(unit) and type(UnitGUID) == "function" then
    local ok, unitGUID = pcall(UnitGUID, unit)
    if ok and IsUsableString(unitGUID) then
      return unitGUID
    end
  end

  if contextData.lineID ~= nil and NS.ChatScanner and NS.ChatScanner.GetSenderGUIDByLineID then
    local cached = NS.ChatScanner.GetSenderGUIDByLineID(contextData.lineID)
    if IsUsableString(cached) then
      return cached
    end
  end

  return nil
end

local function IsSelf(guid)
  if type(UnitGUID) ~= "function" then
    return false
  end
  local ok, selfGUID = pcall(UnitGUID, "player")
  return ok and guid == selfGUID
end

local function IsRegionalNames()
  return NS.Compat and NS.Compat.RegionalNames and NS.Compat.RegionalNames() or false
end

local function ResolveTarget(contextData)
  local guid = ResolveGUID(contextData)
  local regional = IsRegionalNames()
  local name = IsUsableName(contextData.name) and contextData.name or nil
  local realm = nil
  if regional then
    -- Blizzard fills .surname instead of .server here, and only on unit menus;
    -- name-only menus leave the full name unsplit in .name.
    if name and IsUsableName(contextData.surname) then
      name = NS.Compat.FullName(name, contextData.surname)
    end
  else
    realm = IsUsableName(contextData.server) and contextData.server or nil
  end

  -- Fall back to the unit so a blocked actor never shows as a bare GUID.
  if not name and IsUsableString(contextData.unit) and type(UnitName) == "function" then
    local ok, unitName, unitRealm = pcall(UnitName, contextData.unit)
    if ok and IsUsableName(unitName) then
      if regional then
        name = NS.Compat.FullName(unitName, IsUsableName(unitRealm) and unitRealm or nil)
      else
        name = unitName
        realm = realm or (IsUsableName(unitRealm) and unitRealm or nil)
      end
    end
  end

  -- On Forever the hyphen split would file the surname as a realm.
  if regional then
    name = NS.Compat.NormalizeFullName(name)
  else
    name, realm = NormalizeTarget(name, realm)
  end

  -- A reopened chat link can lack its lineID. Reuse the same-session name ->
  -- GUID mapping only while that GUID is still manually blocked; otherwise a
  -- name-only menu would get a one-click Block.
  if not guid then
    local remembered = RememberedTarget(name, realm)
    if remembered and NS.DB and NS.DB.IsManuallyBlocked and NS.DB.IsManuallyBlocked(remembered.guid) then
      guid = remembered.guid
    end
  end

  -- A roster row can hand back a Kstring; resolve the real name from the GUID
  -- so the token is never stored.
  if not name and guid and string.find(guid, "^Player%-") and type(GetPlayerInfoByGUID) == "function" then
    local ok, _, _, _, _, _, infoName, infoRealm = pcall(GetPlayerInfoByGUID, guid)
    if ok and IsUsableName(infoName) then
      if regional then
        -- What the realm return holds on Forever is unverified; never store it.
        name = NS.Compat.NormalizeFullName(infoName)
      else
        name = infoName
        realm = realm or (IsUsableName(infoRealm) and infoRealm or nil)
      end
    end
  end

  -- Player-* is the only GUID namespace blockedActors is keyed in. Battle.net
  -- accounts, pets and creatures all reach these menus and must not be stored.
  if not guid or not string.find(guid, "^Player%-") then
    return nil
  end

  return guid, name, realm
end

local function SenderLabel(name, realm)
  if name and realm then
    return name .. "-" .. realm
  end
  return name or L["this player"]
end

local function AddDisabledButton(rootDescription, label)
  local entry = rootDescription:CreateButton(label, function() end)
  if entry and entry.SetEnabled then
    entry:SetEnabled(false)
  end
  return entry
end

local function OnBlockClicked(guid, name, realm)
  if not NS.DB or not NS.DB.BlockActorManually then
    return
  end

  if NS.DB.BlockActorManually(guid, name, realm) then
    RememberTarget(guid, name, realm)
    Print(L["Blocked %s. Undo in /sift config > Blocked."]:format(SenderLabel(name, realm)))
  else
    Print(L["%s is already blocked."]:format(SenderLabel(name, realm)))
  end
end

local CONFIRM_DIALOG = "SIFT_CONFIRM_BLOCK_PLAYER"
local confirmRegistered = false

-- Registered once at login. Roster rows only: chat and unit menus stay one click.
local function RegisterConfirmDialog()
  if confirmRegistered then
    return true
  end
  if type(StaticPopupDialogs) ~= "table" or type(StaticPopup_Show) ~= "function" then
    return false
  end
  StaticPopupDialogs[CONFIRM_DIALOG] = {
    OnAccept = function(_, data)
      if type(data) == "table" then
        OnBlockClicked(data.guid, data.name, data.realm)
      end
    end,
    timeout = 60,
    whileDead = true,
    hideOnEscape = true,
  }
  confirmRegistered = true
  return true
end

function PlayerMenu.ShowPopup(which, ...)
  local dialog = StaticPopupDialogs and StaticPopupDialogs[which]
  if not dialog or type(StaticPopup_Show) ~= "function" then return end
  if which == CONFIRM_DIALOG then
    if NS.ChatScanner and NS.ChatScanner.IsGuildDiscordAvailable and NS.ChatScanner.IsGuildDiscordAvailable() then
      dialog.text = L["Block %s? Sift will hide their messages in your chat windows: say, yell, whispers, emotes, channels, and guild, officer and community chat. Their messages still show in the chat inside the guild and Communities window, and in party, raid and instance chat."] .. " " .. L["Guild Discord chat stays visible unless you turn it on in /sift config > Blocked."]
    else
      dialog.text = L["Block %s? Sift will hide their messages in your chat windows: say, yell, whispers, emotes, channels, and guild, officer and community chat. Their messages still show in the chat inside the guild and Communities window, and in party, raid and instance chat."]
    end
    dialog.button1 = L["Confirm"]
    dialog.button2 = CANCEL or L["Cancel"]
  end
  return StaticPopup_Show(which, ...)
end

local function AddBlockEntry(_owner, rootDescription, contextData, confirm)
  if type(contextData) ~= "table" or rootDescription == nil then
    return
  end

  local guid, name, realm = ResolveTarget(contextData)

  -- Your own menu, including the menu on your own chat lines. Nothing to offer,
  -- and an "unavailable" note here would just be noise.
  if guid and IsSelf(guid) then
    return
  end

  if not guid then
    -- A chat line Sift did not read, or one already pushed out of the ring:
    -- say the entry is unavailable rather than letting it vanish.
    if contextData.lineID ~= nil then
      AddDisabledButton(rootDescription, L["Block (Sift) - unavailable for this message"])
    end
    return
  end

  -- Already blocked: show the state rather than hiding the entry. Unblocking
  -- stays in Config > Blocked.
  if NS.DB and NS.DB.IsManuallyBlocked and NS.DB.IsManuallyBlocked(guid) then
    AddDisabledButton(rootDescription, L["Blocked (Sift)"])
    return
  end

  rootDescription:CreateButton(L["Block (Sift)"], function()
    if confirm then
      PlayerMenu.ShowPopup(CONFIRM_DIALOG, SenderLabel(name, realm), nil, { guid = guid, name = name, realm = realm })
    else
      OnBlockClicked(guid, name, realm)
    end
  end)
end

-- Separate closures fix the confirm flag at registration, so an extra argument
-- from a future client can never flip it.
local function AddOneClickEntry(owner, rootDescription, contextData)
  AddBlockEntry(owner, rootDescription, contextData, false)
end

local function AddRosterBlockEntry(owner, rootDescription, contextData)
  AddBlockEntry(owner, rootDescription, contextData, true)
end

function PlayerMenu.Initialize()
  if registered then
    return false
  end

  -- Feature-detected, not gated on retail: clients that tag unit menus
  -- differently simply never fire the callback.
  if type(Menu) ~= "table" or type(Menu.ModifyMenu) ~= "function" then
    DevLog("PlayerMenu: Menu.ModifyMenu unavailable; right-click block is off.")
    return false
  end

  local count = 0
  local function RegisterTags(tags, callback)
    for _, which in ipairs(tags) do
      -- Patch churn is silent: a failed tag registration is only logged when the attached add-on is on.
      if pcall(Menu.ModifyMenu, "MENU_UNIT_" .. which, callback) then
        count = count + 1
      else
        DevLog("PlayerMenu: could not register MENU_UNIT_" .. which)
      end
    end
  end

  RegisterTags(MENU_WHICH, AddOneClickEntry)

  -- A roster row gets no entry, never a one-click fallback, if the
  -- confirmation dialog cannot be registered.
  if RegisterConfirmDialog() then
    RegisterTags(ROSTER_WHICH, AddRosterBlockEntry)
  end

  registered = count > 0
  return registered
end

NS.PlayerMenu = PlayerMenu
return PlayerMenu
