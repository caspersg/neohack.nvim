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
M.move_enemies = function()
  -- move enemies
  local enemies = map.scan_buf(state.current_bufnr)
  -- message.notify("enemies " .. vim.inspect(enemies))
  for _, enemy in ipairs(enemies) do
    if enemy.health:check_dead() then
      message.notify(string.gsub(enemy.name, "_corpse", "") .. " died")
    else
      local targets = map.get_visible_entities(state.current_bufnr, enemy, enemy.vision:view_distance())
      enemy.decision:choose_target(targets)
      enemy.movement:move_closer_to_target(enemy.movement.enemy_try_move)
      if enemy.combat.hit_highlight then
        view_buffer.highlight_hit(enemy.movement.row, enemy.movement.col, enemy.combat.hit_highlight, 400)
      end
      enemy.combat.hit_highlight = nil
    end
  end
end

---comment
M.move_friends = function()
  -- move friends
  local _, friends = map.scan_buf(state.current_bufnr)
  -- message.notify("friends " .. vim.inspect(friends))
  for _, friend in ipairs(friends) do
    if friend.health:check_dead() then
      message.notify(string.gsub(friend.name, "_corpse", "") .. " died")
    else
      local targets = map.get_visible_entities(state.current_bufnr, friend, friend.vision:view_distance())
      friend.decision:choose_target(targets)
      friend.movement:move_closer_to_target(friend.movement.friend_try_move)
      if friend.combat.hit_highlight then
        view_buffer.highlight_hit(friend.movement.row, friend.movement.col, friend.combat.hit_highlight, 400)
      end
      friend.combat.hit_highlight = nil
    end
  end
end

return M
