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

---comment
M.move_entities = function()
  -- move enemies
  local enemies, friends = map.scan_buf(state.current_level)
  M.make_moves(enemies)
  M.make_moves(friends)
end

---comment
---@param movers Entity[]
M.make_moves = function(movers)
  for _, mover in ipairs(movers) do
    if mover.health:check_dead() then
      message.action(mover, string.gsub(mover.name, constant_defs.corpse_suffix, "") .. " died")
    else
      mover.decision:choose_action()
    end
  end
end

M.player_moved = function(this_turn_ms, last_turn_delta)
  local enemies, friends = map.scan_buf(state.current_level)
  M.make_async_moves(this_turn_ms, last_turn_delta, enemies)
  M.make_async_moves(this_turn_ms, last_turn_delta, friends)
end

---comment
---@param this_turn_ms number time of this turn
---@param last_turn_delta number milliseconds since last turn
---@param movers Entity[]
M.make_async_moves = function(this_turn_ms, last_turn_delta, movers)
  for _, mover in ipairs(movers) do
    local expected_turn_delta = last_turn_delta / (1 / mover.attributes.speed)
    local move_time = mover.movement.last_turn_at + expected_turn_delta

    if move_time < this_turn_ms then
      -- move is due now
      -- message.debug("ready to move", move_time, "mover", mover.name, "speed", mover.attributes.speed)
      M.move(mover, this_turn_ms)
    end

    local next_move_time = mover.movement.last_turn_at + expected_turn_delta
    if state.async_moves and next_move_time > 0 and next_move_time < this_turn_ms + last_turn_delta then
      -- next move should happen before next player turn
      local time_of_move = next_move_time - this_turn_ms
      message.debug("async move in", next_move_time, time_of_move, "mover", mover.name, "speed", mover.attributes.speed)
      -- TODO: doing async moves causes buffer changes, which causes another tick
      api.async.defer(function()
        M.move(mover, api.async.get_time())
        state.update = true
      end, time_of_move)
    else
      -- message.debug("not ready to move", move_time, "mover", mover.name, "speed", mover.attributes.speed)
    end
  end
end

M.move = function(mover, this_turn_ms)
  mover.movement.last_turn_at = this_turn_ms
  if mover.health:check_dead() then
    message.action(mover, string.gsub(mover.name, constant_defs.corpse_suffix, "") .. " died")
  else
    mover.decision:choose_action()
  end
end

return M
