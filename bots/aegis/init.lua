--[[
  Aegis init shim — loaded once per bot from bot_generic.lua.

  Currently emits a single "bot_init" event per bot when the bot script
  first loads. That's enough to verify the substrate end-to-end:

    1. A bot match starts
    2. Lua loads bot_generic.lua per bot
    3. bot_generic.lua require's bots/aegis/init
    4. This file emits via aegis/telemetry
    5. telemetry.lua POSTs to http://127.0.0.1:8765/event
    6. harness/telemetry_sidecar.py appends to matches/raw/<id>.jsonl

  If matches/raw/<id>.jsonl ends up with at least one event per bot
  after a test match, the substrate works.

  Anything more (per-decision telemetry, error wrappers, GSI correlation)
  goes in separate modules under bots/aegis/ — keep this file boring.
]]

local Telemetry = require(GetScriptDirectory()..'/aegis/telemetry')

-- Best-effort identity capture. GetBot exists during bot script loading.
local hero_name = "unknown"
local team = "unknown"
local ok_bot, bot = pcall(GetBot)
if ok_bot and bot ~= nil then
  local ok_name, name = pcall(function() return bot:GetUnitName() end)
  if ok_name and name then hero_name = name end
  local ok_team, t = pcall(function() return bot:GetTeam() end)
  if ok_team and t then
    -- 2 = radiant, 3 = dire per Valve constants
    team = (t == 2) and "radiant" or (t == 3) and "dire" or tostring(t)
  end
end

Telemetry.emit({
  kind = "bot_init",
  bot = hero_name,
  team = team,
})

return Telemetry
