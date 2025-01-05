--- game events
---

local M = {}

local message = require("neohack.message")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local view_buffer = require("neohack.view_buffer")

---comment
---@return boolean
M.in_sneak_move = function()
  local mode = vim.api.nvim_get_mode().mode
  local block_visual = "\22"
  --- TODO: should line or block mode be different?
  return mode == "v" or mode == "V" or mode == block_visual
end

---comment
M.player_move = function()
  state.player:set_position_from_cursor()

  if M.in_sneak_move() then
    state.player:player_sneak_move()
  else
    state.player:player_hit_move()
  end
end

---comment
M.move_entities = function()
  -- move enemies
  local enemies, friends = map.scan_buf(state.current_bufnr)
  M.make_moves(enemies)
  M.make_moves(friends)
end

---comment
---@param movers Entity[]
M.make_moves = function(movers)
  for _, mover in ipairs(movers) do
    if mover.health:check_dead() then
      message.notify(string.gsub(mover.name, "_corpse", "") .. " died")
    else
      mover.decision:choose_action()
      if mover.combat.hit_highlight then
        view_buffer.highlight_hit(mover.movement.row, mover.movement.col, mover.combat.hit_highlight, 400)
      end
      mover.combat.hit_highlight = nil
    end
  end
end

return M
