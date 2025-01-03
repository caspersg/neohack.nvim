--- game events
---

local M = {}

local Def = require("neohack.def")
local defs = require("neohack.defs")
local message = require("neohack.message")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local utils = require("neohack.utils")
local Move = require("neohack.move")
local view_buffer = require("neohack.view_buffer")
local constant_defs = require("neohack.constant_defs")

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
  if M.in_sneak_move() then
    state.player:player_sneak_move()
  else
    state.player:player_hit_move()
  end
end

---comment
M.move_enemies = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  local enemies = map.scan_buf(state.current_bufnr)
  -- message.notify("enemies " .. vim.inspect(enemies))
  for _, enemy in ipairs(enemies) do
    if enemy.health:check_dead() then
      message.notify(string.gsub(enemy.name, "_corpse", "") .. " died")
    else
      enemy.movement:move_closer_to(finalRow, finalCol, enemy.movement.enemy_try_move)
      if enemy.combat.hit_highlight then
        view_buffer.highlight_hit(enemy.movement.row, enemy.movement.col, enemy.combat.hit_highlight, 400)
      end
      enemy.combat.hit_highlight = nil
    end
  end
end

---comment
M.move_friends = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move friends
  local _, friends = map.scan_buf(state.current_bufnr)
  -- message.notify("friends " .. vim.inspect(friends))
  for _, friend in ipairs(friends) do
    if friend.health:check_dead() then
      message.notify(string.gsub(friend.name, "_corpse", "") .. " died")
    else
      friend.movement:move_closer_to(finalRow, finalCol, friend.movement.friend_try_move)
      if friend.combat.hit_highlight then
        view_buffer.highlight_hit(friend.movement.row, friend.movement.col, friend.combat.hit_highlight, 400)
      end
      friend.combat.hit_highlight = nil
    end
  end
end

M.say = function(words)
  local word_str = table.concat(words, " ")
  message.notify("You said: " .. word_str)

  local spell_names = ""
  ---@type Entity[]
  local casting = {}
  for _, spell_item in pairs(state.player.inventory:get_spell_items()) do
    if string.find(word_str, spell_item.inscription.inscription) ~= nil then
      table.insert(casting, spell_item)
      spell_names = spell_names .. spell_item.inscription.effect.name .. " "
    end
  end
  if #casting > 0 then
    message.notify("Casting " .. spell_names)
  end

  local row, col = buffer.get_under_cursor()
  local enemies, items = map.scan_area(state.current_bufnr, row, col, state.player.vision:view_distance())

  local seen = {}
  for _, enemy in ipairs(enemies) do
    table.insert(seen, enemy)
  end
  for _, item in ipairs(items) do
    table.insert(seen, item)
  end

  for _, entity in ipairs(seen) do
    local cast = (#casting > 0 and " cast " .. spell_names) or ""
    if string.find(word_str, entity.name) ~= nil then
      if entity.type == Def.DefType.enemy then
        message.notify(entity.name .. " heard you" .. cast)
      end
      for _, spell in ipairs(casting) do
        spell.inscription.effect.cast(entity, 1)
        message.notify("Cast " .. spell.inscription.effect.name .. " on " .. entity.name)
      end
    end
  end
end

return M
