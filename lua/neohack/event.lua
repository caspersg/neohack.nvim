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

return M
