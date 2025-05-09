--- game events
---

local M = {}

local message = require("neohack.message")
local map = require("neohack.map")
local state = require("neohack.state")
local constant_defs = require("neohack.constant_defs")
local api = require("neohack.api")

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
    -- TODO: add a speed attribute
    local expected_turn_delta = last_turn_delta / mover.attributes.speed
    if mover.movement.last_turn_at + expected_turn_delta < this_turn_ms then
      -- message.debug("mover", mover.name, "ready to move", "with randomness", mover.attributes.randomness)
      mover.movement.last_turn_at = this_turn_ms
      if mover.health:check_dead() then
        message.action(mover, string.gsub(mover.name, constant_defs.corpse_suffix, "") .. " died")
      else
        mover.decision:choose_action()
      end
    else
      -- message.debug("mover", mover.name, "not ready to move", "with randomness", mover.attributes.randomness)
    end
  end
end

return M
