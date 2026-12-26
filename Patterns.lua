-- Sift/Patterns.lua
-- Hand-written decoder + Match API. Stable across pattern releases.

local Patterns = {}
local _compiled, _services = {}, {}
local _data = nil
local _hasOrdered = false
local _context = {}

-- All groups are required once a service rule is loaded. Data generation reads
-- this list too, so data and loader cannot disagree.
Patterns.ContextGroups = {
  "gate", "sellers", "cues", "endings", "closings", "trims",
  "leveled", "timed", "quantities", "counted", "clock",
}

local function _bxor(a, b)
  if bit and bit.bxor then return bit.bxor(a, b) end
  local r, p = 0, 1
  for _ = 1, 32 do
    local aBit, bBit = a % 2, b % 2
    if aBit ~= bBit then r = r + p end
    a, b, p = math.floor(a / 2), math.floor(b / 2), p * 2
  end
  return r
end

local function _decode(encoded, entryIndex, seedLow, seedHigh)
  local bytes = {}
  for j = 1, #encoded do
    local b = string.byte(encoded, j)
    -- Must match the pattern encoder exactly; any drift silently decodes all
    -- patterns to garbage with no error.
    local mask = (seedLow + j + seedHigh * (entryIndex + 1)) % 256
    bytes[j] = string.char(_bxor(b, mask))
  end
  return table.concat(bytes)
end

function Patterns._InjectDataForTest(data)
  _data = data
  _context = {}
  _compiled, _services = {}, {}
  _hasOrdered = false
end

function Patterns._InjectCompiledForTest(compiled)
  _data = _data or { version = 2 }
  _compiled, _services, _context = compiled, {}, {}
  _hasOrdered = false
  for i = 1, #compiled do
    if compiled[i].mode == "ordered" then _hasOrdered = true; break end
  end
end

function Patterns:LoadOnInit()
  if not _data then return false end
  _context = {}
  _compiled, _services = {}, {}
  _hasOrdered = false
  assert(_data.version == 1 or _data.version == 2 or _data.version == 3,
    "PatternData version mismatch: expected 1, 2, or 3, got " .. tostring(_data.version))
  for i, entry in ipairs(_data.entries) do
    local service = entry.m == "service"
    if service then
      assert(_data.version == 3 and entry.x == nil and type(entry.e) == "table"
        and #entry.e >= 2, "PatternData service rule metadata is invalid")
    elseif entry.m ~= nil or entry.x ~= nil then
      _hasOrdered = true
      assert(_data.version == 3 and entry.m == "ordered" and type(entry.x) == "number"
        and entry.x > 0 and entry.x < math.huge and entry.x == math.floor(entry.x) and type(entry.e) == "table"
        and #entry.e >= 2, "PatternData ordered rule metadata is invalid")
    end
    if type(entry.e) == "table" then
      local tokens = {}
      for k = 1, #entry.e do
        tokens[k] = _decode(entry.e[k], i, _data.seedLow, _data.seedHigh)
      end
      local target = service and _services or _compiled
      target[#target + 1] = {
        category = entry.c, weight = entry.w, ruleId = entry.id, tokens = tokens,
        mode = entry.m, window = entry.x,
      }
    else
      _compiled[#_compiled + 1] = {
        category = entry.c, weight = entry.w, ruleId = entry.id,
        pattern  = _decode(entry.e, i, _data.seedLow, _data.seedHigh),
      }
    end
  end
  if #_services > 0 then
    local context = {}
    for _, name in ipairs(Patterns.ContextGroups) do
      local group = type(_data.context) == "table" and _data.context[name]
      assert(type(group) == "table" and #group > 0, "PatternData context block is invalid")
      context[name] = {}
      for i, encoded in ipairs(group) do
        context[name][i] = _decode(encoded, 0, _data.seedLow, _data.seedHigh)
      end
    end
    _context = context
  end
  return true
end

local function orderedMatch(text, tokens, window)
  local firstStart = 1
  while true do
    firstStart = string.find(text, tokens[1], firstStart, true)
    if not firstStart then return false end
    local lastEnd = firstStart + #tokens[1] - 1
    local matched = true
    for k = 2, #tokens do
      local nextStart = string.find(text, tokens[k], lastEnd + 1, true)
      if not nextStart then
        return false
      end
      lastEnd = nextStart + #tokens[k] - 1
      if lastEnd - firstStart + 1 > window then
        matched = false
        break
      end
    end
    if matched and lastEnd - firstStart + 1 <= window then return true end
    firstStart = firstStart + 1
  end
end

local function findsAny(text, expressions)
  for _, expression in ipairs(expressions) do
    if text:find(expression) then return true end
  end
  return false
end

local function seller(raw, context)
  local text = raw:lower():gsub("^%s*{%a+}", "")
  if text:find('"', 1, true) or text:find("“", 1, true) or text:find("”", 1, true) then return false end
  return findsAny(text, context.sellers)
end

local function serviceClose(text, context)
  local body = text
  for _, trim in ipairs(context.trims) do body = body:gsub(trim, "") end
  body = body:gsub("[%s!%.%,%-]+$", "")
  for _, tail in ipairs(context.closings) do
    if body:find("%f[%a]" .. tail .. "$") then return true end
  end
  if findsAny(body, context.leveled) then
    return body:find("%f[%d]%d%d?%d?%-%d%d?%d?%f[%D]") ~= nil
  end
  if findsAny(body, context.timed) then
    if body:find("%f[%d]%d+%-%d+%f[%D]") then return true end
    local count = body:match(context.counted[1])
    if tonumber(count) then return true end
    for _, quantity in ipairs(context.quantities) do
      if count == quantity then return true end
    end
  end
  return false
end

-- `context` holds the decoded groups named in ContextGroups.
function Patterns.ServiceContext(raw, context)
  if not seller(raw, context) or raw:find("?", 1, true) then return false end
  local text = raw:lower():gsub("{%a+}%s*$", ""):gsub("[%s!%.]+$", "")
  -- Reject quotation boundaries only; apostrophes inside a name are common.
  if text:find("^%s*'") or text:find("'$") or text:find("‘",1,true) or text:find("’$",1) then
    return false
  end
  local words = " " .. text:gsub("[^a-z]+", " ") .. " "
  for _, cue in ipairs(context.cues) do
    if words:find(cue, 1, true) then return false end
  end
  if text:find("%f[%a]" .. context.closings[1] .. "$") then return true end
  for _, tail in ipairs(context.endings) do
    if text:find("%f[%a]" .. tail .. "$") then return serviceClose(text, context) end
  end
  local hour,minute = text:match(context.clock[1])
  return hour ~= nil and tonumber(hour) < 24 and tonumber(minute) < 60
    and serviceClose(text, context)
end

local function appendServices(text, raw, hits)
  local gate = _context.gate
  if not raw or not gate or not text:find(gate[1], 1, true) then return hits end
  local accepted = false
  for i = 1, #_services do
    local rule = _services[i]
    local match = true
    for k = 1, #rule.tokens do
      if not text:find(rule.tokens[k], 1, true) then
        match = false
        break
      end
    end
    if match then
      if not accepted then
        if not Patterns.ServiceContext(raw, _context) then return hits end
        accepted = true
      end
      hits[#hits + 1] = { category = rule.category, weight = rule.weight, ruleId = rule.ruleId }
    end
  end
  return hits
end

function Patterns:Match(cleansedText, raw)
  local hits = {}
  -- Fast path when no ordered rule is loaded; keep it in step with the loop
  -- below, which differs only by the ordered branch.
  if not _hasOrdered then
    for i = 1, #_compiled do
      local p = _compiled[i]
      local hit
      if p.tokens then
        hit = true
        for k = 1, #p.tokens do
          if not string.find(cleansedText, p.tokens[k], 1, true) then
            hit = false
            break
          end
        end
      else
        hit = string.find(cleansedText, p.pattern, 1, true) ~= nil
      end
      if hit then
        hits[#hits + 1] = { category = p.category, weight = p.weight, ruleId = p.ruleId }
      end
    end
    return appendServices(cleansedText, raw, hits)
  end
  for i = 1, #_compiled do
    local p = _compiled[i]
    local hit
    if p.tokens then
      if p.mode == "ordered" then
        hit = orderedMatch(cleansedText, p.tokens, p.window)
      else
        hit = true
        for k = 1, #p.tokens do
          if not string.find(cleansedText, p.tokens[k], 1, true) then
            hit = false
            break
          end
        end
      end
    else
      hit = string.find(cleansedText, p.pattern, 1, true) ~= nil
    end
    if hit then
      hits[#hits + 1] = { category = p.category, weight = p.weight, ruleId = p.ruleId }
    end
  end
  return appendServices(cleansedText, raw, hits)
end

local _, NS = ...
if NS then
  NS.Patterns = Patterns
  _data = NS.PatternsData  -- TOC loads PatternData.lua before this file
end
return Patterns
