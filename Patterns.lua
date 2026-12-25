-- Sift/Patterns.lua
-- Hand-written decoder + Match API. Stable across pattern releases.

local Patterns = {}
local _compiled, _services = {}, {}
local _data = nil
local _hasOrdered = false
local _closings = {}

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
    -- Must match the pattern encoder exactly; any drift silently decodes every
    -- pattern to garbage with no error.
    local mask = (seedLow + j + seedHigh * (entryIndex + 1)) % 256
    bytes[j] = string.char(_bxor(b, mask))
  end
  return table.concat(bytes)
end

function Patterns._InjectDataForTest(data)
  _data = data
  _closings = {}
  _compiled, _services = {}, {}
  _hasOrdered = false
end

function Patterns._InjectCompiledForTest(compiled)
  _data = _data or { version = 2 }
  _compiled, _services, _closings = compiled, {}, {}
  _hasOrdered = false
  for i = 1, #compiled do
    if compiled[i].mode == "ordered" then _hasOrdered = true; break end
  end
end

function Patterns:LoadOnInit()
  if not _data then return false end
  _closings = {}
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
    assert(type(_data.closings) == "table" and #_data.closings > 0, "Missing service endings")
    for i, encoded in ipairs(_data.closings) do
      _closings[i] = _decode(encoded, 0, _data.seedLow, _data.seedHigh)
    end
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

local cues = {" i saw ", " they said ", " was the ad ", " said in ", " keeps posting ",
              " report ", " scam ", " quoted ", " stop spamming ", " is this "}
local endings = {"afk", "pst", "whisper me", "dm for more", "dm for info",
                 "me for info", "runs today", "runs tonight", "run today", "run tonight"}
local quantities = {two=true, three=true, four=true, five=true, six=true, seven=true,
                    eight=true, nine=true, ten=true, eleven=true, twelve=true}

local function seller(raw)
  local text = raw:lower():gsub("^%s*{%a+}", "")
  if text:find('"', 1, true) or text:find("“", 1, true) or text:find("”", 1, true) then return false end
  return text:find("^%W*wts%f[%W]") ~= nil
    or text:find("^%s*runs%s+starting%f[%W].-%f[%w]wts%f[%W]") ~= nil
    or text:find("^%s*runs%s+every%f[%W].-%f[%w]wts%f[%W]") ~= nil
end
-- Require service language immediately before optional contact instructions.
-- Exclude generic time and AFK endings on unrelated items and professions.
local function serviceClose(text, closings)
  local body = text:gsub("%s+dm%s+for%s+%a+$", ""):gsub("%s+/w%s+me%s+for%s+info$", "")
    :gsub("%s+whisper%s+me$", ""):gsub("%s+pst$", ""):gsub("[%s!%.%,%-]+$", "")
  for _, tail in ipairs(closings) do
    if body:find("%f[%a]" .. tail .. "$") then return true end
  end
  if body:find("%f[%a]ready[%s,]+can%s+afk$") or body:find("%f[%a]ready%s+now%s+afk$")
      or body:find("%f[%a]ready%s+afk$") then
    return body:find("%f[%d]%d%d?%d?%-%d%d?%d?%f[%D]") ~= nil
  end
  if body:find("%f[%a]starting%s+at%s+%d%d?:%d%d%a?%a?$")
      or body:find("%f[%a]starting%s+%a+%s+at%s+%d%d?:%d%d%a?%a?$") then
    local count = body:match("(%w+)%s+items%f[%A]")
    return body:find("%f[%d]%d+%-%d+%f[%D]") ~= nil or tonumber(count) ~= nil or quantities[count] == true
  end
  return false
end
function Patterns.ServiceContext(raw, closings)
  if not seller(raw) or raw:find("?", 1, true) then return false end
  local text = raw:lower():gsub("{%a+}%s*$", ""):gsub("[%s!%.]+$", "")
  -- ASCII apostrophes inside a boss name are common. Reject quotation
  -- boundaries separately from ordinary possessives and contractions.
  if text:find("^%s*'") or text:find("'$") or text:find("‘",1,true) or text:find("’$",1) then
    return false
  end
  local words = " " .. text:gsub("[^a-z]+", " ") .. " "
  for _, cue in ipairs(cues) do
    if words:find(cue, 1, true) then return false end
  end
  -- A positive closing cue trades recall for fewer copied offers. A bare
  -- offer copied verbatim still has exactly the same evidence as the sale.
  -- The first service ending also stands alone without contact instructions.
  if text:find("%f[%a]" .. closings[1] .. "$") then return true end
  for _, tail in ipairs(endings) do
    if text:find("%f[%a]" .. tail .. "$") then return serviceClose(text, closings) end
  end
  local hour,minute = text:match("%f[%a]at%s+(%d%d?):(%d%d)%a?%a?$")
  return hour ~= nil and tonumber(hour) < 24 and tonumber(minute) < 60
    and serviceClose(text, closings)
end


local function appendServices(text, raw, hits)
  if not raw or not text:find("wts", 1, true) then return hits end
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
        if not Patterns.ServiceContext(raw, _closings) then return hits end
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
