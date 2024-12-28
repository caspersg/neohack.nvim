--- game events
---

local M = {}

local Def = require("neohack.def")
local defs = require("neohack.defs")
local message = require("neohack.message")
local player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local moves = require("neohack.moves")
local Entity = require("neohack.entity")
local utils = require("neohack.utils")
local chance = require("neohack.chance")
local Move = require("neohack.move")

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
    player.player_sneak_move()
  else
    player.player_hit_move()
  end
end

---comment
---@param mover Entity
---@param move Move
M.make_move = function(mover, move)
  local new_row, new_col = mover.row + move.row, mover.col + move.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  if entity and entity.char == defs.floor.char and new_row > 0 and new_col > 0 then
    -- message.notify("making move " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    buffer.set_entity_at_cell(mover.row, mover.col, defs.new_floor(mover.row, mover.col))
    buffer.set_highlight(mover.row, mover.col, nil)

    buffer.set_entity_at_cell(new_row, new_col, mover)
    -- TODO: without this it leaves a hit to the enemy location
    if mover.visible then
      buffer.set_highlight(new_row, new_col, Entity.enemy_highlight)
    end
    return true
  else
    -- message.notify("can't move to " .. char or "" .. " " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    return false
  end
end

---comment
---@param mover Entity
---@param target_row integer
---@param target_col integer
---@param try_move function
M.move_closer_to = function(mover, target_row, target_col, try_move)
  local move_list = mover:moves_by_distance(target_row, target_col)
  local in_fear = false
  if mover.scared > math.random() then
    move_list = utils.reverse_array(move_list)
    in_fear = true
  end
  -- message.notify("moves " .. vim.inspect(moves))
  if math.random() < mover.randomness then
    -- randomly do a random move
    -- message.notify("random move")
    M.make_move(mover, move_list[math.random(#move_list)])
  else
    -- message.notify("move " .. mover.name .. vim.inspect(move_list))
    for _, move in ipairs(move_list) do
      if try_move(mover, move, in_fear, target_row, target_col) then
        return
      end
    end
  end
end

---comment
---@param mover Entity
---@param move Move
---@param in_fear boolean
---@param target_row integer
---@param target_col integer
---@return boolean move successful
M.enemy_try_move = function(mover, move, in_fear, target_row, target_col)
  local new_row = mover.row + move.row
  local new_col = mover.col + move.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  local player_row, player_col = buffer.get_under_cursor()
  -- message.notify( "move " .. mover.name .. " to 'nil' " .. vim.inspect(move) .. " dist: " .. move.dist .. " r:" .. mover.row + move.row .. " c:" .. mover.col + move.col)
  if entity then
    -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
    -- invincible for a couple of moves
    if new_row == player_row and new_col == player_col then
      if state.turn_counter < 2 then
        player.dodge(mover)
      else
        -- hit player
        player.hit_by(mover, target_row, target_col)
      end
      return true
    elseif entity and entity.type == Def.DefType.friend then
      M.entity_attack_entity(mover, entity)
    else
      M.make_move(mover, move)
      if in_fear then
        message.notify("The " .. mover.name .. " is scared")
      end
      return true
    end
  end
  return false
end

---comment
---@param mover Entity
---@param move Move
---@param in_fear boolean
---@param target_row integer
---@param target_col integer
---@return boolean move successful
M.friend_try_move = function(mover, move, in_fear, target_row, target_col)
  local new_row = mover.row + move.row
  local new_col = mover.col + move.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  local player_row, player_col = buffer.get_under_cursor()
  -- message.notify( "move " .. mover.name .. " to 'nil' " .. vim.inspect(move) .. " dist: " .. move.dist .. " r:" .. mover.row + move.row .. " c:" .. mover.col + move.col)
  if entity then
    -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
    -- invincible for a couple of moves
    if new_row == player_row and new_col == player_col then
      state.player.health = state.player.health + 0.5
      message.notify(mover.name .. " Hugged you")
    elseif entity and entity.type == Def.DefType.enemy then
      M.entity_attack_entity(mover, entity)
    else
      M.make_move(mover, move)
      if in_fear then
        message.notify("The " .. mover.name .. " is scared")
      end
      return true
    end
  end
  return false
end

---comment
M.move_enemies = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  local enemies = map.scan_buf(state.current_bufnr)
  -- message.notify("enemies " .. vim.inspect(enemies))
  for _, enemy in ipairs(enemies) do
    if enemy:check_dead() then
      message.notify(string.gsub(enemy.name, "_corpse", "") .. " died")
    else
      M.move_closer_to(enemy, finalRow, finalCol, M.enemy_try_move)
      if enemy.hit_highlight then
        buffer.highlight_hit(enemy.row, enemy.col, enemy.hit_highlight, 400)
      end
      enemy.hit_highlight = nil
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
    if friend:check_dead() then
      message.notify(string.gsub(friend.name, "_corpse", "") .. " died")
    else
      M.move_closer_to(friend, finalRow, finalCol, M.friend_try_move)
      if friend.hit_highlight then
        buffer.highlight_hit(friend.row, friend.col, friend.hit_highlight, 400)
      end
      friend.hit_highlight = nil
    end
  end
end

---comment
---@param attacker Entity
---@param target Entity
------@return boolean if hit was successful
M.entity_attack_entity = function(attacker, target)
  if chance.action_success(1, attacker.hit_rate, target.vision, player.hit_threshold) then
    target.health = target.health - attacker.damage
    attacker.hit_highlight = defs.hit_by_highlight
    target.hit_highlight = defs.hitting_highlight
    if target:check_dead() then
      message.notify(attacker.name .. " Killed " .. target.name .. " for " .. attacker.damage)
    else
      message.notify(attacker.name .. " Hit " .. target.name .. " for " .. attacker.damage)
    end
    return true
  else
    message.notify(attacker.name .. " Missed " .. target.name)
    return false
  end
end

---comment
---@param direction string hjkl
M.kick = function(direction)
  local move = Move.directions[direction]
  if move == nil then
    return
  end
  local player_row, player_col = buffer.get_under_cursor()
  local kick_row, kick_col = player_row + move.row, player_col + move.col
  local target = buffer.get_entity_at_pos(kick_row, kick_col)
  if target then
    -- message.notify("Kicking " .. target.row .. " " .. target.col .. " kick " .. kick_row .. " " .. kick_col)
    if target.char == defs.enemy_corpse then
      local item = player.enemy_drop_item(target)
      if item then
        local spawn_point = buffer.get_entity_at_pos(target.row + move.row, target.col + move.col)
        if spawn_point and spawn_point.type == Def.DefType.floor then
          buffer.set_entity_at_cell(target.row + move.row, target.col + move.col, item)
          return
        end
      end
    end

    if M.make_move(target, move) then
      message.notify("Kicked " .. target.name)
    else
      message.notify("Kick failed on " .. target.name)
    end
  else
    message.notify("Kicked the air")
  end
end

M.say = function(words)
  local word_str = table.concat(words, " ")
  message.notify("You said: " .. word_str)

  local spell_names = ""
  ---@type Entity[]
  local casting = {}
  for _, spell_item in pairs(player.get_spell_items()) do
    if string.find(word_str, spell_item.inscription.inscription) ~= nil then
      table.insert(casting, spell_item)
      spell_names = spell_names .. spell_item.inscription.inscription .. " "
    end
  end
  if #casting > 0 then
    message.notify("Casting " .. spell_names)
  end

  local row, col = buffer.get_under_cursor()
  local enemies, items = map.scan_area(state.current_bufnr, row, col, player.view_distance())

  for _, enemy in ipairs(enemies) do
    local cast = (#casting > 0 and " cast " .. spell_names) or ""
    if string.find(word_str, string.upper(enemy.name)) ~= nil then
      message.notify("The " .. enemy.name .. " HEARD you" .. cast)
      for _, spell in ipairs(casting) do
        spell.inscription.effect.cast(enemy, 1)
        message.notify("Cast " .. string.upper(spell.inscription.effect.name) .. " on " .. enemy.name)
      end
    elseif string.find(word_str, enemy.name) ~= nil then
      message.notify("The " .. enemy.name .. " heard you" .. cast)
      for _, spell in ipairs(casting) do
        spell.inscription.effect.cast(enemy, 0.6)
        message.notify("Cast " .. spell.inscription.effect.name .. " on " .. enemy.name)
      end
    end
  end

  for _, item in ipairs(items) do
    if string.find(word_str, string.upper(item.name)) ~= nil then
      for _, spell in ipairs(casting) do
        spell.inscription.effect.cast(item, 1)
        message.notify("Cast " .. string.upper(spell.inscription.effect.name) .. " on " .. item.name)
      end
    elseif string.find(word_str, item.name) ~= nil then
      for _, spell in ipairs(casting) do
        spell.inscription.effect.cast(item, 0.6)
        message.notify("Cast " .. spell.inscription.effect.name .. " on " .. item.name)
      end
    end
    -- enemy:hear()
  end
end

return M
