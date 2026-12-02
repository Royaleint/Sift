-- Sift/FoundryCheck.lua
-- Load-time floor check on the active Foundry-1.0 copy. When it is older than
-- Sift needs, set NS.foundryTooOld (read by FirstRunChooser.lua and Init.lua,
-- which then do nothing) and print one chat line.

local _, NS = ...
local L = NS.L

local MIN_BUILD = 3

local F = _G.Foundry_1_0
if type(F) ~= "table" then
  return
end

local function BuildAtLeastFloor(owner)
  local build = type(owner) == "table" and rawget(owner, "_build")
  return type(build) == "number" and build >= MIN_BUILD
end

if BuildAtLeastFloor(F) and BuildAtLeastFloor(rawget(F, "Lifecycle")) then
  return
end

NS.foundryTooOld = true

local source = rawget(F, "SOURCE")
local message
if type(source) == "string" and source ~= "" and source ~= "Foundry-1.0" and source ~= "Foundry-1.0_DevBuild" then
  message = L["did not start: %s loaded an older copy of Foundry-1.0. Update %s and Foundry-1.0, then type /reload."]:format(source, source)
else
  message = L["did not start: Foundry-1.0 is out of date. Update Foundry-1.0 to version 1.0.116 or newer, then type /reload."]
end

message = "|cff33ff99Sift|r " .. message
if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
  DEFAULT_CHAT_FRAME:AddMessage(message)
else
  print(message)
end
