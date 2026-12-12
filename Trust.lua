-- Sift/Trust.lua
-- Senders the filter skips: GM/dev flags, the allowlist, friends, Battle.net
-- friends and group members. Also owns the saved allowlist.

local _, NS = ...
local Trust = {}

local allowlist = {}

local function ClearTable(tbl)
  if type(wipe) == "function" then
    wipe(tbl)
    return
  end

  for key in pairs(tbl) do
    tbl[key] = nil
  end
end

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

local function SafeCall(fn, ...)
  if type(fn) ~= "function" then
    return false, nil
  end

  local ok, result = pcall(fn, ...)
  if not ok then
    return false, nil
  end
  return true, result
end

local function Now()
  if type(GetServerTime) == "function" then
    return GetServerTime()
  end
  return time()
end

local function IsFriend(guid)
  if not C_FriendList or type(C_FriendList.IsFriend) ~= "function" then
    return false
  end

  local ok, result = SafeCall(C_FriendList.IsFriend, guid)
  return ok and result == true
end

local function IsBattleNetFriend(guid)
  if not C_BattleNet or type(C_BattleNet.GetGameAccountInfoByGUID) ~= "function" then
    return false
  end

  local ok, accountInfo = SafeCall(C_BattleNet.GetGameAccountInfoByGUID, guid)
  return ok and type(accountInfo) == "table" and accountInfo.gameAccountID ~= nil
end

local function TokenHasGUID(token, guid)
  local ok, unitGUID = SafeCall(UnitGUID, token)
  return ok and unitGUID == guid
end

local function IsRosterCount(value, maximum, minimum)
  return not IsSecret(value)
    and type(value) == "number"
    and value >= minimum
    and value <= maximum
    and value == math.floor(value)
end

local function GetRosterScan()
  local ok, isRaid = SafeCall(rawget(_G, "IsInRaid"))
  if not ok or IsSecret(isRaid) or type(isRaid) ~= "boolean" then
    return nil
  end

  if isRaid then
    local countOK, count = SafeCall(rawget(_G, "GetNumGroupMembers"))
    if not countOK or not IsRosterCount(count, 40, 1) then
      return nil
    end
    return "raid", count
  end

  local countOK, count = SafeCall(rawget(_G, "GetNumSubgroupMembers"))
  if not countOK or not IsRosterCount(count, 4, 0) then
    return nil
  end
  return "party", count
end

local function IsGrouped(guid)
  if not IsUsableString(guid) then
    return false
  end

  if TokenHasGUID("player", guid) then
    return true
  end

  local prefix, count = GetRosterScan()
  if prefix then
    for index = 1, count do
      if TokenHasGUID(prefix .. index, guid) then
        return true
      end
    end
    return false
  end

  for index = 1, 4 do
    if TokenHasGUID("party" .. index, guid) then
      return true
    end
  end

  for index = 1, 40 do
    if TokenHasGUID("raid" .. index, guid) then
      return true
    end
  end

  return false
end

function Trust.Initialize()
  Trust.RefreshAllowlistFromDB()
end

function Trust.RefreshAllowlistFromDB()
  ClearTable(allowlist)

  local global = NS.DB and NS.DB.GetGlobal and NS.DB.GetGlobal()
  local stored = global and global.allowlist
  if type(stored) ~= "table" then
    return
  end

  for guid, entry in pairs(stored) do
    if type(guid) == "string" and type(entry) == "table" then
      allowlist[guid] = entry
    end
  end
end

function Trust.IsAllowlisted(guid)
  if not IsUsableString(guid) then
    return false
  end
  return allowlist[guid] ~= nil
end

-- Returns added, clearedManualBlock. The second value is for callers that tell
-- the user what happened; it can be true even when the first is false, because
-- re-allowing an already-allowlisted player still has to lift a manual block.
function Trust.AddAllowlist(guid, name, realm, source)
  if not IsUsableString(guid) then
    return false, false
  end

  -- Allowing supersedes a manual block; without this the manual-block check
  -- ahead of Trust keeps suppressing and "Restore + Always allow" does nothing.
  local clearedManualBlock = false
  if NS.DB and NS.DB.IsManuallyBlocked and NS.DB.IsManuallyBlocked(guid)
     and NS.DB.RemoveBlockedActor then
    clearedManualBlock = NS.DB.RemoveBlockedActor(guid) == true
  end

  if Trust.IsAllowlisted(guid) then
    return false, clearedManualBlock
  end

  if source ~= "manual" and source ~= "history" and source ~= "import" then
    source = "manual"
  end

  local entry = {
    name = IsUsableString(name) and name or nil,
    realm = IsUsableString(realm) and realm or nil,
    addedAt = Now(),
    lastSeenAt = Now(),
    source = source,
  }

  allowlist[guid] = entry

  local global = NS.DB and NS.DB.GetGlobal and NS.DB.GetGlobal()
  if global then
    global.allowlist = global.allowlist or {}
    global.allowlist[guid] = entry
  end

  return true, clearedManualBlock
end

function Trust.RemoveAllowlist(guid)
  if not IsUsableString(guid) or not allowlist[guid] then
    return false
  end

  allowlist[guid] = nil

  local global = NS.DB and NS.DB.GetGlobal and NS.DB.GetGlobal()
  if global and global.allowlist then
    global.allowlist[guid] = nil
  end

  return true
end

function Trust.GetAllowlist()
  local copy = {}
  for guid, entry in pairs(allowlist) do
    local entryCopy = {}
    for key, value in pairs(entry) do
      entryCopy[key] = value
    end
    copy[guid] = entryCopy
  end
  return copy
end

-- The saved list and the lookup share this entry. Only a rename advances
-- the seen date, even when several chat frames receive the same line.
local function RefreshAllowlistName(entry, sender)
  if not IsUsableString(sender) or sender == entry.name then return end
  if sender:find("[%c|]") or sender:find("^[-%s]")
    or sender:find("[-%s]$") or sender:find("%-%-") then
    return
  end
  local stored = entry.name
  local compat = NS.Compat
  if not (compat and compat.RegionalNames) or not IsUsableString(stored) then return end

  local name, realm
  if compat.RegionalNames() then
    -- Older entries can have the surname in the realm field.
    stored = compat.NormalizeFullName(compat.FullName(stored, entry.realm))
    name = compat.NormalizeFullName(sender)
    if not stored or not name or (stored:find(" ", 1, true) and not name:find(" ", 1, true)) then
      return
    end
  else
    -- Regional names can be unavailable early in login. Only split a
    -- realm on clients whose naming scheme is already known.
    if not (compat.isRetail or compat.isClassicFamily or compat.isMistsClassic) then return end
    if stored:find(" ", 1, true) then return end
    name, realm = sender:match("^([^%-]+)%-(.+)$")
    name = name or sender
    if name:find("%s") or (realm and realm:find("^%s")) then return end
    realm = realm or entry.realm
  end
  if name == stored then return end
  local ok, seen = SafeCall(Now)
  if not ok or type(seen) ~= "number" then return end
  entry.name, entry.realm, entry.lastSeenAt = name, realm, seen
end

-- Returns the source that fired, or nil. An allowlist match can refresh
-- the saved identity from the chat sender.
function Trust.TrustReason(guid, name, flag)
  if IsSecret(flag) then
    flag = nil
  end
  if flag == "GM" or flag == "DEV" then
    return "flag"
  end

  if not IsUsableString(guid) then
    return nil
  end

  local entry = allowlist[guid]
  if entry then
    RefreshAllowlistName(entry, name)
    return "allowlist"
  end

  if IsFriend(guid) then
    return "friend"
  end
  -- No guild trust: IsPlayerInGuildFromGUID means "in any guild", not "my guild".
  -- Do not re-add without a real same-guild check.
  if IsBattleNetFriend(guid) then
    return "bnet"
  end
  if IsGrouped(guid) then
    return "group"
  end

  return nil
end

function Trust.IsTrusted(guid, name, flag)
  return Trust.TrustReason(guid, name, flag) ~= nil
end

NS.Trust = Trust
return Trust
