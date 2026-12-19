-- Sift/History.lua
-- The per-character block record: append, restore, retroactive block, trimming,
-- and the lifetime and retained stats built from it.

local _, NS = ...
local History = {}

local DEFAULT_RECENT_LIMIT = 10
local MAX_PRINT_LIMIT = 25
-- Meta keys, never a category. Copies in ChatScanner, History and HistoryPanel:
-- keep all three in step.
local IGNORED_BREAKDOWN_KEYS = {
  MixedScript = true,
  BlockedActor = true,
  Flood = true,
  -- Not a category; older saved rows still carry a Throttle weight, so keep it
  -- excluded. Repeat blocks are counted in stats.throttled.
  Throttle = true,
  -- Manual blocks carry ManualBlock = 1, which is not a category either.
  ManualBlock = true,
}

-- Bumped by every function below that changes a stored record or a lifetime
-- counter, so HistoryPanel can skip a re-read when nothing changed. Any new
-- write to history after login, in this file or elsewhere, must bump it too.
local dataRevision = 0

local function BumpRevision()
  dataRevision = dataRevision + 1
end

function History.GetRevision()
  return dataRevision
end

local function GetChar()
  return NS.DB and NS.DB.GetChar and NS.DB.GetChar()
end

local function GetSettings()
  return NS.DB and NS.DB.GetSettings and NS.DB.GetSettings()
end

local function MaxEntries()
  local settings = GetSettings()
  local value = settings and tonumber(settings.historyMaxEntries) or 1000
  if value < 100 then return 100 end
  if value > 5000 then return 5000 end
  return value
end

-- A custom-rule block is always filed under Custom, even when another category
-- carries a larger weight.
local function RecordCategory(record)
  if type(record) ~= "table" then return nil end
  if record.customRule then return "Custom" end

  local breakdown = record.breakdown
  if type(breakdown) ~= "table" then return nil end
  local bestCat, bestVal
  for cat, val in pairs(breakdown) do
    local numeric = tonumber(val) or 0
    if not IGNORED_BREAKDOWN_KEYS[cat] and numeric > 0
       and (not bestVal or numeric > bestVal) then
      bestCat, bestVal = cat, numeric
    end
  end
  return bestCat
end

-- Flood is a reason, not a category, so it gets its own counts.
-- IsFloodBadgeRow must match HistoryPanel's RenderRow badge condition (no
-- category, a Flood weight, not a manual block), for any outcome.
-- IsFloodOnlyBlock counts blocked rows only. `category`: pass RecordCategory's
-- result if already computed (false for "none"); nil computes it here.
local function IsFloodBadgeRow(record, category)
  if type(record) ~= "table" then return false end
  if record.reason == "manual-block" then return false end
  if category == nil then category = RecordCategory(record) end
  if category then return false end
  local breakdown = record.breakdown
  return type(breakdown) == "table" and (tonumber(breakdown.Flood) or 0) > 0
end

local function IsFloodOnlyBlock(record, category)
  if type(record) ~= "table" then return false end
  if (record.outcome or "blocked") ~= "blocked" then return false end
  return IsFloodBadgeRow(record, category)
end

local function CountRetained(history)
  local retained = {
    detections = 0,
    blocked = 0,
    passThru = 0,
    restored = 0,
    bySurface = {},
    byCategory = {},
    floodCount = 0,
    floodBadgeCount = 0,
  }

  for index = 1, #history do
    local record = history[index]
    if type(record) == "table" then
      local surface = record.surface or "chat"
      retained.detections = retained.detections + 1
      retained.bySurface[surface] = (retained.bySurface[surface] or 0) + 1
      local outcome = record.outcome or "blocked"
      if outcome == "restored" then
        retained.restored = retained.restored + 1
      elseif outcome == "pass-thru" then
        retained.passThru = retained.passThru + 1
      else
        retained.blocked = retained.blocked + 1
      end
      local bestCat = RecordCategory(record)
      if bestCat then
        retained.byCategory[bestCat] = (retained.byCategory[bestCat] or 0) + 1
      end
      -- `or false`: nil would mean "not supplied" and recompute the category.
      if IsFloodBadgeRow(record, bestCat or false) then
        retained.floodBadgeCount = retained.floodBadgeCount + 1
      end
      if IsFloodOnlyBlock(record, bestCat or false) then
        retained.floodCount = retained.floodCount + 1
      end
    end
  end

  return retained
end

local function CopyStats(stats)
  local copy = {
    detections = tonumber(stats and stats.detections) or 0,
    blocked = tonumber(stats and stats.blocked) or 0,
    passThru = tonumber(stats and stats.passThru) or 0,
    restored = tonumber(stats and stats.restored) or 0,
    bySurface = {},
    byCategory = {},
    throttled = tonumber(stats and stats.throttled) or 0,
    bubblesSuppressed = tonumber(stats and stats.bubblesSuppressed) or 0,
  }

  if stats and type(stats.bySurface) == "table" then
    for surface, count in pairs(stats.bySurface) do
      copy.bySurface[surface] = tonumber(count) or 0
    end
  end
  if stats and type(stats.byCategory) == "table" then
    for category, count in pairs(stats.byCategory) do
      copy.byCategory[category] = tonumber(count) or 0
    end
  end

  return copy
end

local function EnsureStats(char)
  char.stats = char.stats or {}
  local stats = char.stats
  stats.bySurface = type(stats.bySurface) == "table" and stats.bySurface or {}

  if stats.initialized ~= true then
    local retained = CountRetained(char.history or {})
    stats.detections = retained.detections
    stats.blocked = retained.blocked
    stats.restored = retained.restored
    stats.bySurface = retained.bySurface
    stats.passThru = retained.passThru
    stats.byCategory = retained.byCategory
    -- throttled and bubblesSuppressed are not in history records and cannot be rebuilt; keep any saved value.
    stats.throttled = stats.throttled or 0
    stats.bubblesSuppressed = stats.bubblesSuppressed or 0
    stats.initialized = true
  else
    stats.detections = tonumber(stats.detections) or 0
    stats.blocked = tonumber(stats.blocked) or 0
    stats.restored = tonumber(stats.restored) or 0
    stats.passThru = tonumber(stats.passThru) or 0
    stats.byCategory = type(stats.byCategory) == "table" and stats.byCategory or {}
    stats.throttled = tonumber(stats.throttled) or 0
    stats.bubblesSuppressed = tonumber(stats.bubblesSuppressed) or 0
  end

  return stats
end

local function IncrementStats(char, record)
  local stats = EnsureStats(char)
  local surface = record.surface or "chat"

  stats.detections = (tonumber(stats.detections) or 0) + 1
  local outcome = record.outcome or "blocked"
  if outcome == "restored" then
    stats.restored = (tonumber(stats.restored) or 0) + 1
  elseif outcome == "pass-thru" then
    stats.passThru = (tonumber(stats.passThru) or 0) + 1
  else
    stats.blocked = (tonumber(stats.blocked) or 0) + 1
  end
  stats.bySurface[surface] = (tonumber(stats.bySurface[surface]) or 0) + 1

  local bestCat = RecordCategory(record)
  if bestCat then
    stats.byCategory[bestCat] = (tonumber(stats.byCategory[bestCat]) or 0) + 1
  end
end

function History.Append(record)
  local char = GetChar()
  if not char or type(record) ~= "table" then
    return nil
  end

  char.history = char.history or {}
  char.historyCursor = (tonumber(char.historyCursor) or 0) + 1

  record.id = char.historyCursor
  record.surface = record.surface or "chat"
  record.outcome = record.outcome or "blocked"
  record.reason = record.reason or "score"
  IncrementStats(char, record)

  char.history[#char.history + 1] = record

  local maxEntries = MaxEntries()
  while #char.history > maxEntries do
    table.remove(char.history, 1)
  end

  BumpRevision()
  return record.id
end

-- Returns the live records, not copies (copying would churn memory on every
-- panel show). Do not mutate them; changes go through MarkRestored /
-- RetroactiveBlock / Append by id.
function History.GetRecent(limit)
  local char = GetChar()
  local history = char and char.history or {}
  local count = tonumber(limit) or DEFAULT_RECENT_LIMIT
  if count < 1 then count = DEFAULT_RECENT_LIMIT end
  if count > MAX_PRINT_LIMIT then count = MAX_PRINT_LIMIT end

  local out = {}
  for index = #history, 1, -1 do
    out[#out + 1] = history[index]
    if #out >= count then break end
  end
  return out
end

function History.GetAll()
  local char = GetChar()
  local history = char and char.history or {}
  local out = {}
  for index = #history, 1, -1 do
    out[#out + 1] = history[index]
  end
  return out
end

function History.MarkRestored(id)
  if id == nil then return false end
  local char = GetChar()
  local history = char and char.history or {}
  for index = 1, #history do
    local record = history[index]
    if record.id == id then
      if record.outcome ~= nil and record.outcome ~= "blocked" then return false end
      -- A legacy stats rebuild must see the record before this restore.
      local stats = EnsureStats(char)
      record.outcome = "restored"
      if record.evidenceToken and NS.DB.WithdrawActorEvidence then
        NS.DB.WithdrawActorEvidence(record)
      end
      stats.restored = stats.restored + 1
      BumpRevision()
      return true
    end
  end
  return false
end

function History.GetStats()
  local char = GetChar()
  local history = char and char.history or {}
  local lifetime = char and CopyStats(EnsureStats(char)) or CopyStats(nil)
  local retained = CountRetained(history)

  return {
    lifetime = lifetime,
    retained = retained,
  }
end

-- Account-wide totals, summed live across every stored character. char.stats
-- is a lifetime counter that trimming never touches, so the sum is accurate
-- without a stored global total.
function History.GetAccountStats()
  local total = {
    detections = 0, blocked = 0, passThru = 0, restored = 0,
    throttled = 0, bubblesSuppressed = 0,
    bySurface = {}, byCategory = {},
  }
  local retainedTotal = 0
  local floodTotal = 0

  -- The raw store, because DB.GetChar() returns only the current character.
  local charTable = NS.DB and NS.DB.db and NS.DB.db.sv and NS.DB.db.sv.char
  if type(charTable) == "table" then
    for _, charData in pairs(charTable) do
      if type(charData) == "table" then
        if type(charData.stats) == "table" then
          local stats = charData.stats
          total.detections = total.detections + (tonumber(stats.detections) or 0)
          total.blocked = total.blocked + (tonumber(stats.blocked) or 0)
          total.passThru = total.passThru + (tonumber(stats.passThru) or 0)
          total.restored = total.restored + (tonumber(stats.restored) or 0)
          total.throttled = total.throttled + (tonumber(stats.throttled) or 0)
          total.bubblesSuppressed = total.bubblesSuppressed + (tonumber(stats.bubblesSuppressed) or 0)
          if type(stats.bySurface) == "table" then
            for surface, count in pairs(stats.bySurface) do
              total.bySurface[surface] = (total.bySurface[surface] or 0) + (tonumber(count) or 0)
            end
          end
          if type(stats.byCategory) == "table" then
            for category, count in pairs(stats.byCategory) do
              total.byCategory[category] = (total.byCategory[category] or 0) + (tonumber(count) or 0)
            end
          end
        end
        if type(charData.history) == "table" then
          local history = charData.history
          retainedTotal = retainedTotal + #history
          -- Same IsFloodOnlyBlock predicate as the per-character view, so the
          -- two cannot define Flood differently. No badge count: nothing reads
          -- one account-wide.
          for index = 1, #history do
            local record = history[index]
            if IsFloodOnlyBlock(record, RecordCategory(record) or false) then
              floodTotal = floodTotal + 1
            end
          end
        end
      end
    end
  end

  return {
    lifetime = total,
    retained = { detections = retainedTotal, floodCount = floodTotal },
  }
end

function History.Clear()
  local char = GetChar()
  if not char then
    return 0
  end

  -- historyCursor is not reset: ids stay unique, so report targets keyed by id
  -- never land on a new row.
  local history = char.history or {}
  local count = #history
  if type(wipe) == "function" then
    wipe(history)
  else
    for index = #history, 1, -1 do
      history[index] = nil
    end
  end
  char.history = history
  BumpRevision()
  return count
end

function History.TrimToMax(maxEntries)
  local char = GetChar()
  local history = char and char.history or {}
  local max = tonumber(maxEntries) or MaxEntries()
  if max < 100 then max = 100 end
  if max > 5000 then max = 5000 end

  local removed = 0
  while #history > max do
    table.remove(history, 1)
    removed = removed + 1
  end
  if removed > 0 then BumpRevision() end
  return removed
end

local function BulkTrimOldest(history, max)
  local n = #history
  if n <= max then return 0 end
  local shift = n - max
  for i = 1, max do history[i] = history[i + shift] end
  for i = max + 1, n do history[i] = nil end
  return shift
end

local function EvictToGlobalCap(charTable, globalCap)
  local total = 0
  for _, charData in pairs(charTable) do
    if type(charData) == "table" and type(charData.history) == "table" then
      total = total + #charData.history
    end
  end
  if total <= globalCap then return 0 end

  local refs, refCount = {}, 0
  for charKey, charData in pairs(charTable) do
    if type(charData) == "table" and type(charData.history) == "table" then
      local h = charData.history
      for idx = 1, #h do
        if type(h[idx]) == "table" then
          refCount = refCount + 1
          refs[refCount] = {
            ts      = tonumber(h[idx].ts) or 0,
            charKey = charKey,
            idx     = idx,
          }
        end
      end
    end
  end
  if refCount <= globalCap then return 0 end

  table.sort(refs, function(a, b) return a.ts < b.ts end)
  local toDrop = refCount - globalCap
  local dropByChar = {}
  for i = 1, toDrop do
    local r = refs[i]
    dropByChar[r.charKey] = dropByChar[r.charKey] or {}
    dropByChar[r.charKey][r.idx] = true
  end

  for charKey, dropSet in pairs(dropByChar) do
    local h = charTable[charKey].history
    local kept, k = {}, 0
    for idx = 1, #h do
      if not dropSet[idx] then
        k = k + 1
        kept[k] = h[idx]
      end
    end
    for idx = 1, k do h[idx] = kept[idx] end
    for idx = k + 1, #h do h[idx] = nil end
  end

  return toDrop
end

function History.TrimAllCharacters()
  if not NS.DB or not NS.DB.db or not NS.DB.db.sv then return 0, 0 end
  -- The raw store, because DB.GetChar() returns only the current character.
  local charTable = NS.DB.db.sv.char
  if type(charTable) ~= "table" then return 0, 0 end

  -- Caps are clamped when settings are written and repaired, so they are
  -- trusted here unclamped (tests rely on small caps); `or N` covers nil.
  local settings   = (NS.DB.GetSettings and NS.DB.GetSettings()) or {}
  local perCharCap = tonumber(settings.historyMaxEntries) or 300
  local globalCap  = tonumber(settings.historyGlobalMaxEntries) or 1000

  local perCharRemoved = 0
  for _, charData in pairs(charTable) do
    if type(charData) == "table" and type(charData.history) == "table" then
      perCharRemoved = perCharRemoved + BulkTrimOldest(charData.history, perCharCap)
    end
  end
  local globalRemoved = EvictToGlobalCap(charTable, globalCap)
  if perCharRemoved > 0 or globalRemoved > 0 then BumpRevision() end
  return perCharRemoved, globalRemoved
end

function History.IncrementThrottled()
  local char = GetChar()
  if not char then return end
  local stats = EnsureStats(char)
  stats.throttled = (tonumber(stats.throttled) or 0) + 1
  BumpRevision()
end

function History.IncrementBubblesSuppressed()
  local char = GetChar()
  if not char then return end
  local stats = EnsureStats(char)
  stats.bubblesSuppressed = (tonumber(stats.bubblesSuppressed) or 0) + 1
  BumpRevision()
end

function History.RetroactiveBlock(id)
  local char = GetChar()
  local history = char and char.history or {}
  for index = 1, #history do
    local record = history[index]
    if record.id == id and record.outcome == "pass-thru" then
      record.outcome = "blocked"
      local stats = EnsureStats(char)
      stats.passThru = math.max(0, (tonumber(stats.passThru) or 0) - 1)
      stats.blocked = (tonumber(stats.blocked) or 0) + 1
      BumpRevision()
      return true
    end
  end
  return false
end

function History.RebuildByCategory()
  local char = GetChar()
  if not char then return 0 end
  local retained = CountRetained(char.history or {})
  local stats = EnsureStats(char)
  stats.byCategory = retained.byCategory or {}
  local total = 0
  for _, count in pairs(stats.byCategory) do
    total = total + (tonumber(count) or 0)
  end
  BumpRevision()
  return total
end

NS.History = History
return History
