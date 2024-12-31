--- player stuff
---

local utils = require("neohack.utils")
local fuse = require("neohack.fuse")
local Def = require("neohack.def")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local Entity = require("neohack.entity")
local chance = require("neohack.chance")
local view_buffer = require("neohack.view_buffer")

local M = {
  ---@type number required to search a corpse
  corpse_threshold = 0.5,
  ---@type number required to search the map
  search_threshold = 0.5,
  ---@type number required to sneak
  sneak_threshold = 0.5,
  ---@type number required to dodge
  dodge_threshold = 0.5,
  ---@type number required to hit
  hit_threshold = 0.5,
  ---@type number player ability to sneak
  fuse_low_threshold = 0.3,
  ---@type number player ability to sneak
  fuse_high_threshold = 0.8,

  ---@type function
  handle_down = nil,
  ---@type function
  handle_up = nil,
}

---comment
---@return boolean
M.is_dead = function()
  return not state.player.alive or state.player.health <= 0
end

---comment
M.player_sneak_move = function()
  local _, _, entity = buffer.get_under_cursor()
  if chance.action_success(M.sneak_skill(), 0, entity.vision, M.sneak_threshold) then
    message.notify("Sneaked past a " .. entity.name)
  else
    view_buffer.move_prev_cursor()
    message.notify("Sneaked failed")
  end
  M.store_previous_position()
end

---comment
M.player_hit_move = function()
  local row, col, entity = buffer.get_under_cursor()
  -- TODO: refactor to put hit logic inside the entity
  if row == state.corpse.row and col == state.corpse.col then
    -- delete to pickup
    -- M.hit_corpse(row, col)
  elseif entity.type == Def.DefType.item then
    -- delete to pickup
    -- M.hit_item(row, col, defs.item_defs[curr])
  elseif entity.type == Def.DefType.floor then
    -- do nothing
  elseif entity.type == Def.DefType.friend then
    view_buffer.move_prev_cursor()
    entity.health = entity.health + 0.5
    message.notify("Hugged " .. entity.name)
  elseif entity.type == Def.DefType.enemy then
    M.hit_enemy(row, col)
  elseif entity.type == Def.DefType.terrain then
    M.hit_terrain(row, col, entity)
  else -- assume other characters are terrain
    M.hit_terrain(row, col, entity)
  end

  M.store_previous_position()
  -- TODO: do we need to mark the player?
  -- mark the player position
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.player)
end

M.store_previous_position = function()
  -- message.notify("store prev position")
  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
end

---comment
---@param entity Entity
---@return boolean
M.can_pickup = function(entity)
  return entity.type == Def.DefType.item or entity.type == Def.DefType.floor
end

---comment
---@param entity Entity
M.pickup = function(entity)
  if entity.char == defs.player_corpse then
    M.pickup_player_corpse()
  elseif entity.type == Def.DefType.item then
    M.pickup_item(entity)
  else
    -- do nothing
  end
end

--- collect items from your corpse
M.pickup_player_corpse = function()
  for _, value in ipairs(state.corpse.items) do
    table.insert(state.player.items, value)
  end
  state.corpse = { row = nil, col = nil, items = {} }
  message.notify("Got your corpse.")
end

---comment
---@param entity Entity
---@return Entity | nil
M.enemy_drop_item = function(entity)
  local resistance = (entity.randomness and entity.randomness * 0.3) or 0
  if chance.action_success(M.search_skill(), 0.3, resistance, M.corpse_threshold) then
    return defs.new_random_item(nil, nil)
  else
    message.notify("Empty corpse.")
    return nil
  end
end

--- pick up item
---@param item Entity
M.pickup_item = function(item)
  table.insert(state.player.items, 1, item)
  message.notify("Got a " .. item.name)
end

--- bounce off enemies, unless you kill them
---@param row integer
---@param col integer
M.hit_enemy = function(row, col)
  local enemy = buffer.get_entity_at_pos(row, col)
  if enemy then
    local weapon = M.get_weapon()
    -- message.notify("Attacking " .. enemy.name .. " with a " .. vim.inspect(weapon.name))
    if chance.action_success(M.weapon_skill(), weapon.hit_rate, enemy.vision, M.hit_threshold) then
      M.hit_enemy_success(enemy, weapon)
    else
      view_buffer.move_prev_cursor()
      enemy.hit_highlight = defs.missing_highlight
      message.notify("Missed " .. enemy.name)
    end
  end
end

---comment
---@param enemy Entity
---@param weapon Entity
M.hit_enemy_success = function(enemy, weapon)
  local damage = weapon.damage
  if weapon.durability <= 0 then
    damage = weapon.damage * 0.1
  end
  enemy.health = enemy.health - damage
  if enemy:check_dead() then
    table.insert(state.player.bodies, enemy)
    message.notify("Killed " .. enemy.name .. " with a " .. weapon.name .. " for " .. damage)
  else
    enemy.hit_highlight = defs.hitting_highlight
    view_buffer.move_prev_cursor()
    message.notify("Hit " .. enemy.name .. " with a " .. weapon.name .. " for " .. damage)
  end

  weapon.durability = weapon.durability - 1
  if weapon.durability <= 0 then
    message.notify("Broke " .. weapon.name)
  end
end

--- bounce off terrain, optionally take damage
---@param row integer
---@param col integer
---@param terrain Entity
M.hit_terrain = function(row, col, terrain)
  view_buffer.highlight_hit(row, col, defs.hitting_highlight, 150)
  -- bounce off terrain
  view_buffer.move_prev_cursor()
  if terrain.name == "down" then
    local level = M.handle_down()
    message.notify("Went down to " .. level)
  elseif terrain.name == "up" then
    local level = M.handle_up()
    if level then
      message.notify("Went up to " .. level)
    else
      message.notify("Up is blocked. On " .. state.current_floor)
    end
  elseif terrain.damage then
    M.hit_by(terrain, state.prev_cursor.row, state.prev_cursor.col)
  else
    message.notify("Bumped a " .. terrain.name)
  end
end

---comment
---@return Entity
M.get_weapon = function()
  return state.player.slots[state.slots.right_hand] or Entity.new(defs.slap, 0, 0)
end

M.get_wearing = function()
  local wearing = ""
  for name, char in pairs(state.slots) do
    local item = state.player.slots[char]
    local item_name = item and item.name or ""
    wearing = wearing .. name .. ":" .. item_name .. " "
  end
  return wearing
end

---comment
---@return string
M.show_inventory = function()
  local p = state.player
  local parts = {}
  for _, body in pairs(p.bodies) do
    table.insert(parts, body.name)
  end
  local bodies = table.concat(parts, " ")
  local items_str = M.get_inventory_item_with_index()
  return "wearing: " .. M.get_wearing() .. "\nitems:\n" .. items_str .. "\nkills: " .. bodies
end

---comment
---@return string
M.get_inventory_item_with_index = function()
  local items_str = ""
  for index, item in pairs(state.player.items) do
    items_str = items_str .. index .. ":" .. item.name .. "\n"
  end
  return items_str
end

---comment
---comment
---@return Entity[]
M.get_spell_items = function()
  local spells = {}
  for _, item in pairs(state.player.items) do
    if item.inscription then
      table.insert(spells, item)
    end
  end
  return spells
end

---drop the oldest item that matches char
---@param char string
---@return Entity?
M.retrieve_item_char = function(char)
  for i = #state.player.items, 1, -1 do
    if state.player.items[i].char == char then
      local entity = table.remove(state.player.items, i)
      -- TODO: deal with retrieve for action being too verbose
      message.notify("Retrieved " .. entity.char)
      return entity
    end
  end
  message.notify("No " .. char .. " to retrieve")
  return nil
end

---get the named item out of inventory
---@param keys string[] names or indexes
---@return Entity[]?
M.retrieve_items = function(keys)
  local items = {}
  local indexes = {}
  for _, name in ipairs(keys) do
    local found = false
    local index = utils.string_to_int(name)
    if index then
      table.insert(items, state.player.items[index])
      table.insert(indexes, index)
      found = true
    else
      for i, v in ipairs(state.player.items) do
        if v.name == name then
          -- matches first found
          table.insert(items, v)
          table.insert(indexes, i)
          found = true
          break
        end
      end
    end
    if not found then
      message.notify("No " .. name .. " to retrieve")
      -- get all or nothing
      return nil
    end
  end

  -- highest index first, so they all get removed
  table.sort(indexes, function(a, b)
    return a > b
  end)
  for _, index in ipairs(indexes) do
    table.remove(state.player.items, index)
  end
  -- message.notify("Retrieved " .. table.concat(indexes, " "))
  return items
end

---comment
---@param key string
---@param slot string either short or long, eg h or head
M.wear = function(key, slot)
  -- unwear the current item
  local p = state.player
  if #slot > 1 then
    -- handle slot name
    slot = state.slots[slot]
  end
  local current = p.slots[slot]
  if current then
    table.insert(state.player.items, current)
    message.notify("Stowed " .. current.name .. ".")
    p.slots[slot] = nil
  end

  if key == "0" or key == "nothing" then
    return
  end
  local items = M.retrieve_items({ key })
  if items and items[1] then
    p.slots[slot] = items[1]
    message.notify("Wearing " .. items[1].name .. " on " .. state.slot_name(slot))
  else
    return
  end
end

---comment
---@param keys string[]
M.fuse = function(keys)
  local items = M.retrieve_items(keys)
  if not items then
    return
  end
  message.notify("Fusing " .. vim.inspect(items))

  -- got all items, fuse them
  local new_def = items[1]
  for i = 2, #items do
    local latest = fuse.fuse(new_def, items[i], M.fuse_skill(), M.fuse_low_threshold, M.fuse_high_threshold)
    if latest then
      new_def = latest
    end
  end
  local new_item = Entity.new(new_def, 0, 0)
  message.notify("Fused " .. table.concat(keys, " ") .. " into " .. new_item.name)
  M.pickup_item(new_item)
end

---comment
---@param keys string[]
M.look = function(keys)
  for i, key in ipairs(keys) do
    if key == "0" or key == "self" then
      message.notify("Looked at self " .. M.get_attributes())
      table.remove(keys, i)
    end
  end
  local items = M.retrieve_items(keys)
  if not items then
    return
  end
  for _, item in ipairs(items) do
    if item then
      M.pickup_item(item)
      message.notify("Looked at " .. item:look())
    end
  end
end

---comment
---@param keys string[]
M.eat = function(keys)
  local items = M.retrieve_items(keys)
  if not items then
    return
  end
  local eat_skill = M.eat_skill()
  for _, item in ipairs(items) do
    if item then
      local p = state.player
      p.health = p.health + (item.health or 0) - chance.action_eat(eat_skill, 0.8, item.damage)
      -- TODO: make these changes revert after a timer
      p.attributes.view_distance = p.attributes.view_distance + chance.action_eat(eat_skill, 1, item.vision)
      p.attributes.dodge_skill = p.attributes.dodge_skill + chance.action_eat(eat_skill, 0.1, item.randomness)
      p.attributes.weapon_skill = p.attributes.weapon_skill + chance.action_eat(eat_skill, 0.05, item.hit_rate)
      p.attributes.search_skill = p.attributes.search_skill + chance.action_eat(eat_skill, 0.1, item.vision)
      p.attributes.sneak_skill = p.attributes.sneak_skill + chance.action_eat(eat_skill, 0.1, item.vision)
      p.attributes.fuse_skill = p.attributes.fuse_skill + chance.action_eat(eat_skill, 0.1, item.randomness)

      p.attributes.eat_skill = p.attributes.eat_skill + 0.01

      -- TODO what other affects could eating have?
      message.notify("Ate a " .. item.name .. ". health:" .. p.health .. " " .. vim.inspect(p.attributes))
      local row, col = buffer.get_under_cursor()
      M.check_dead(row, col)
    end
  end
end

---comment
---@param keys string[]
M.drop = function(keys)
  local items = M.retrieve_items(keys)
  if not items then
    return
  end
  local row, col = buffer.get_under_cursor()
  for _, item in ipairs(items) do
    -- TODO: allow drop without overwrite
    buffer.set_entity_at_cell(row, col, item)
  end
end

---comment
---@param mover Entity
M.dodge = function(mover)
  message.notify("Dodged " .. mover.name .. ".")
end

---comment
---@return boolean true if player is now dead
M.check_dead = function(row, col)
  if not state.player.alive or state.player.health <= 0 then
    -- TODO: fix not ending game when we die
    state.player.alive = false
    message.notify("YOU DIED " .. M.show_inventory())
    local items = state.player.items
    for _, item in ipairs(state.player.slots) do
      table.insert(items, item)
    end
    state.corpse = { row = row, col = col, items = items }
    buffer.set_entity_at_cell(row, col, defs.new_player_corpse(row, col))
    return true
  end
  return false
end

--- player was hit by something
---@param attacker Entity
---@param row integer
---@param col integer
M.hit_by = function(attacker, row, col)
  -- test dodge success
  if chance.action_success(M.dodge_skill(), 0, attacker.hit_rate or 0, M.dodge_threshold) then
    buffer.highlight_cursor(defs.cursor_dodge_highlight)
    M.dodge(attacker)
  else
    local damage = attacker.damage - M.deflect_skill()
    -- message.notify("damage calc " .. state.player.health .. " " .. M.deflect_skill() .. " " .. attacker.damage)
    if damage > 0 then
      state.player.health = state.player.health - damage
      -- TODO: hit player highlight not working
      -- highlight is set, but cursor overrides it
      buffer.highlight_cursor(defs.cursor_hit_highlight)
      view_buffer.highlight_hit(attacker.row, attacker.col, defs.hit_by_highlight, 200)
      message.notify("Hurt by " .. attacker.name .. " for " .. damage)

      M.check_dead(row, col)
    else
      buffer.highlight_cursor(defs.cursor_dodge_highlight)
      message.notify("Deflected " .. attacker.name)
    end
  end
end

---comment
---@param slot string
---@param attribute string
---@param effectiveness number
---@return number
M.wear_effect = function(slot, attribute, effectiveness)
  local item = state.player.slots[slot]
  return (item and item[attribute] or 0) * effectiveness
end

M.view_distance = function()
  return state.player.attributes.view_distance
    + M.wear_effect(state.slots.head, "vision", 4)
    + M.wear_effect(state.slots.left_hand, "vision", 4)
end

M.dodge_skill = function()
  return state.player.attributes.dodge_skill
    + M.wear_effect(state.slots.feet, "randomness", 0.3)
    + M.wear_effect(state.slots.feet, "hit_rate", 0.2)
end

M.weapon_skill = function()
  return state.player.attributes.weapon_skill + M.wear_effect(state.slots.left_hand, "hit_rate", 0.7)
end

M.search_skill = function()
  return state.player.attributes.search_skill + M.wear_effect(state.slots.head, "vision", 0.7)
end

M.sneak_skill = function()
  return state.player.attributes.sneak_skill + M.wear_effect(state.slots.feet, "vision", 0.7)
end

M.fuse_skill = function()
  return state.player.attributes.fuse_skill + M.wear_effect(state.slots.left_hand, "randomness", 0.7)
end

M.eat_skill = function()
  return state.player.attributes.eat_skill + M.wear_effect(state.slots.body, "randomness", 0.7)
end

M.deflect_skill = function()
  return state.player.attributes.deflect_skill
    + M.wear_effect(state.slots.body, "durability", 0.4)
    + M.wear_effect(state.slots.left_hand, "durability", 0.3)
end

M.get_attributes = function()
  return "health:"
    .. state.player.health
    .. " turns:"
    .. state.turn_counter
    .. " view distance:"
    .. M.view_distance()
    .. " dodge:"
    .. M.dodge_skill()
    .. " weapon:"
    .. M.weapon_skill()
    .. " search:"
    .. M.search_skill()
    .. " sneak:"
    .. M.sneak_skill()
    .. " fuse:"
    .. M.fuse_skill()
    .. " eat:"
    .. M.eat_skill()
    .. " deflect:"
    .. M.deflect_skill()
end

return M
