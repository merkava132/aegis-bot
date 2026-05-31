--[[
  Aegis telemetry — Lua → localhost sidecar.

  POSTs JSON events to http://127.0.0.1:8765/event. The sidecar at
  /mnt/aegis/aegis/harness/telemetry_sidecar.py appends each event
  as one JSONL line, one file per match.

  Design rules:
    1. Telemetry must NEVER crash bots. All calls are pcall'd.
    2. Fire-and-forget — never block bot Think on a network call.
    3. No state across matches — match_id is computed from os.time().
    4. Schema is loose; the sidecar records whatever we send.

  See /mnt/aegis/aegis/harness/README.md for the event-shape contract.
]]

local json = require(GetScriptDirectory()..'/ts_libs/utils/json')

local M = {}

local SIDECAR_URL = "http://127.0.0.1:8765/event"
local MATCH_ID = nil

local function compute_match_id()
  -- DotaTime() is negative pre-horn; os.time() is wall-clock. Both vary
  -- per match. Combined they're a good-enough id for log correlation.
  local t = os.time()
  local r = math.random(100000, 999999)
  return string.format("aegis-%d-%d", t, r)
end

local function get_match_id()
  if MATCH_ID == nil then MATCH_ID = compute_match_id() end
  return MATCH_ID
end

local function send(payload)
  if CreateHTTPRequest == nil then return end  -- sandbox safety

  payload.match_id = payload.match_id or get_match_id()
  if DotaTime ~= nil then payload.game_time = DotaTime() end

  local body = json.encode(payload)
  local req = CreateHTTPRequest("POST", SIDECAR_URL)
  if req == nil then return end
  req:SetHTTPRequestHeaderValue("Content-Type", "application/json")
  req:SetHTTPRequestRawPostBody("application/json", body)
  req:Send(function(response)
    -- Silent on success. Print only on non-2xx so console.log catches breakage.
    if response and response.StatusCode and response.StatusCode >= 300 then
      print(string.format("[aegis] telemetry POST failed: %s", tostring(response.StatusCode)))
    end
  end)
end

function M.emit(event)
  -- Public entry. Always pcall'd so a telemetry bug can never take bots down.
  local ok, err = pcall(send, event)
  if not ok then
    -- Last-ditch: swallow. Telemetry MUST NOT kill bots.
    -- Surfaces in console.log via print, but doesn't propagate.
    pcall(print, "[aegis] telemetry.emit pcall failed: " .. tostring(err))
  end
end

function M.match_id()
  return get_match_id()
end

return M
