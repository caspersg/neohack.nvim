--- game events
---

local M = {}

local message = require("neohack.message")
local map = require("neohack.map")
local state = require("neohack.state")
local constant_defs = require("neohack.constant_defs")
local api = require("neohack.api")
local buffer = require("neohack.buffer")

---comment
M.player_move = function()
  if api.keymaps.in_sneak_mode() then
    state.player.sneak:sneak_on()
    state.player:player_sneak_move()
  else
    state.player:player_hit_move()
  end
end

---@param game_time_ms number time of this turn
---@return boolean true if any moves were made
M.move_entities = function(game_time_ms)
  local enemies, friends = map.scan_buf(state.current_level)
  return M.make_makes(game_time_ms, enemies) or M.make_makes(game_time_ms, friends)
end

---comment
---@param game_time_ms number time of this turn
---@param movers Entity[]
---@return boolean true if any moves were made
M.make_makes = function(game_time_ms, movers)
  local any_moves = false
  for _, mover in ipairs(movers) do
    if M.ready_to_move(game_time_ms, mover) then
      -- move is due now
      M.move(game_time_ms, mover)
      any_moves = true
    end
  end
  return any_moves
end

---@param game_time_ms number
---@param mover Entity
---@return boolean entity is ready to move
M.ready_to_move = function(game_time_ms, mover)
  local expected_turn_delta_ms = mover.attributes.speed * 1000
  local move_time = mover.movement.last_turn_at + expected_turn_delta_ms

  if move_time < game_time_ms then
    -- message.debug(
    --   "ready to move",
    --   game_time_ms,
    --   "mover",
    --   mover.name,
    --   "speed",
    --   mover.attributes.speed,
    --   move_time,
    --   game_time_ms
    -- )
    return true
  else
    -- message.debug(
    --   "not ready to move",
    --   game_time_ms,
    --   "mover",
    --   mover.name,
    --   "speed",
    --   mover.attributes.speed,
    --   move_time,
    --   game_time_ms
    -- )
    return false
  end
end

M.move = function(game_time_ms, mover)
  mover.movement.last_turn_at = game_time_ms
  if mover.health:check_dead() then
    message.action(mover, string.gsub(mover.name, constant_defs.corpse_suffix, "") .. " died")
  else
    mover.decision:choose_action()
  end
end

return M
