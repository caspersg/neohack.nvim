--- player stuff
---

local M = {
  ---@type boolean is player alive?
  alive = true,

  ---@type number how far player can see
  view_distance = 10,
  ---@type number player ability to  dodge attacks
  dodge_rate = 0.3,
  ---@type number player ability to hit
  weapon_skill = 0.5,
  ---@type number player ability to search
  search_skill = 0.5,
  ---@type number player ability to sneak
  sneak_skill = 0.5,

  ---@type number required to search a corpse
  corpse_threshold = 0.5,
  ---@type number required to sneak
  sneak_threshold = 0.5,
  ---@type number required to dodge
  dodge_threshold = 0.5,
  ---@type number required to hit
  hit_threshold = 0.5,
}

local Def = require("neohack.def")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local moves = require("neohack.moves")
local Entity = require("neohack.entity")

---comment
---@return boolean
M.is_dead = function()
  return not M.alive or state.inventory.health <= 0
end

---comment
---@param skill number the actors skill
---@param advantage number some additional offset
---@param resistance number chance against
---@param threshold number required to succeed
---@return boolean
M.action_success = function(skill, advantage, resistance, threshold)
  -- random is either helpful or harmful
  local random = math.random() - 0.5
  local success_chance = skill + advantage - resistance + random
  message.notify(
    "action_success chance: "
      .. success_chance
      .. ", skill:"
      .. skill
      .. ", advantage: "
      .. advantage
      .. ", resistance: "
      .. resistance
      .. ", random: "
      .. random
      .. ", threshold: "
      .. threshold
  )
  return success_chance > threshold
end

---comment
M.player_sneak_move = function()
  local row, col, entity = buffer.get_under_cursor()
  if M.action_success(M.sneak_skill, 0, entity.vision, M.sneak_threshold) then
    message.notify("Sneaked past a " .. entity.name)
  else
    buffer.move_prev_cursor()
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
  elseif entity.type == defs.DefType.item then
    -- delete to pickup
    -- M.hit_item(row, col, defs.item_defs[curr])
  elseif entity.type == defs.DefType.floor then
    -- do nothing
  elseif entity.type == defs.DefType.enemy then
    M.hit_enemy(row, col)
  elseif entity.type == defs.DefType.terrain then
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
  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
end

---comment
---@param char string
---@return boolean
M.can_pickup = function(char)
  return not defs.item_defs[char]
    and char ~= defs.floor.char
    and char ~= defs.player_corpse
    and char ~= defs.enemy_corpse
end

---comment
---@param entity Entity
M.pickup = function(entity)
  if entity.char == defs.player_corpse then
    M.hit_player_corpse()
  elseif entity.char == defs.enemy_corpse then
    M.hit_enemy_corpse(entity)
  elseif entity.type == defs.DefType.item then
    M.hit_item(entity)
  else
    -- do nothing
  end
end

--- collect items from your corpse
M.hit_player_corpse = function()
  for _, value in ipairs(state.corpse.items) do
    table.insert(state.inventory.items, value)
  end
  state.corpse = { row = nil, col = nil, items = {} }
  message.notify("Got your corpse. " .. M.show_inventory())
end

---comment
---@param entity Entity
M.hit_enemy_corpse = function(entity)
  if M.action_success(M.search_skill, 0, entity.randomness or 0, M.corpse_threshold) then
    local item = defs.new_random_of_type(defs.item_defs)
    if item.type ~= defs.DefType.floor then
      M.hit_item(item)
    end
  else
    message.notify("Empty corpse.")
  end
end

--- eat health immediately, or pick up item
---@param item Entity
M.hit_item = function(item)
  if item.health then
    state.inventory.health = state.inventory.health + item.health
    message.notify("Ate a " .. item.name .. ". health:" .. state.inventory.health)
  else
    table.insert(state.inventory.items, 1, item)
    message.notify("Got a " .. item.name)
  end
end

--- bounce off enemies, unless you kill them
---@param row integer
---@param col integer
M.hit_enemy = function(row, col)
  local enemy = buffer.get_entity_at_pos(row, col)
  if enemy then
    ---@type Def
    local weapon = M.get_weapon()
    -- message.notify("Attacking " .. enemy.name .. " with a " .. vim.inspect(weapon.name))
    if M.action_success(M.weapon_skill, weapon.hit_rate, enemy.vision, M.hit_threshold) then
      M.hit_enemy_success(enemy, weapon)
    else
      buffer.move_prev_cursor()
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
  if enemy.health <= 0 then
    table.insert(state.inventory.bodies, enemy)
    message.notify("Killed " .. enemy.name .. " with a " .. weapon.name .. " for " .. damage)
    enemy.char = defs.enemy_corpse
    enemy.block_vision = false
    -- buffer.set_entity_at_cell(row, col, { char = defs.enemy_corpse })
  else
    enemy.hit_highlight = defs.hitting_highlight
    buffer.move_prev_cursor()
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
  buffer.highlight_hit(row, col, defs.hitting_highlight, 150)
  -- bounce off terrain
  buffer.move_prev_cursor()
  if terrain.damage then
    M.hit_by(terrain, state.prev_cursor.row, state.prev_cursor.col)
  else
    message.notify("Bumped a " .. terrain.name)
  end
end

---comment
---@return Entity
M.get_weapon = function()
  return state.inventory.weapon_slot or Entity.new(defs.slap, 0, 0)
end

---comment
---@return string
M.show_inventory = function()
  local i = state.inventory

  local parts = {}
  -- print("bodies " .. vim.inspect(i.bodies))
  for _, body in pairs(i.bodies) do
    table.insert(parts, body.name)
  end
  local bodies = table.concat(parts, " ")
  local items_str = M.get_inventory_item_chars()
  local weapon = M.get_weapon().name
  return "health: " .. i.health .. ", wield: " .. weapon .. ", items: " .. items_str .. ", bodies: " .. bodies
end

---comment
---@return string
M.get_inventory_item_chars = function()
  local items_str = ""
  for _, item in pairs(state.inventory.items) do
    items_str = items_str .. item.char
  end
  return items_str
end

---drop the oldest item that matches char
---@param char string
---@return Entity?
M.retrieve_item = function(char)
  for i = #state.inventory.items, 1, -1 do
    if state.inventory.items[i].char == char then
      local entity = table.remove(state.inventory.items, i)
      message.notify("Retrieved " .. entity.char)
      return entity
    end
  end
  message.notify("No " .. char .. " to retrieve")
  return nil
end

---comment
---@param char string
M.wield = function(char)
  -- unwield the current weapon
  local i = state.inventory
  if i.weapon_slot then
    table.insert(state.inventory.items, 1, i.weapon_slot)
    message.notify("Stowed " .. i.weapon_slot.name .. ". " .. M.show_inventory())
    i.weapon_slot = nil
  end

  local item = M.retrieve_item(char)
  if item then
    i.weapon_slot = item
    message.notify("Wielded " .. item.name .. ". " .. M.show_inventory())
  end
end

---comment
---@param item_chars string[]
M.fuse = function(item_chars)
  local items = {}
  for _, char in ipairs(item_chars) do
    table.insert(items, M.retrieve_item(char))
  end
  for _, item in ipairs(items) do
    if not item then
      -- don't have them all so put them back
      for _, i in ipairs(items) do
        M.hit_item(i)
      end
      message.notify("Missing some items " .. table.concat(item_chars, ""))
      return
    end
  end
  message.notify("Fusing " .. vim.inspect(items))

  -- got all items, fuse them
  local new_def = items[1]
  for i = 2, #items do
    new_def = Def.merge(new_def, items[i])
  end
  local new_item = Entity.new(new_def, 0, 0)
  message.notify("Fused " .. table.concat(item_chars, "") .. " into " .. new_item.name)
  M.hit_item(new_item)
end

---comment
---@param char string
M.examine = function(char)
  local item = M.retrieve_item(char)
  if item then
    M.hit_item(item)
    message.notify("Examine " .. vim.inspect(item))
  end
end

---comment
---@param mover Entity
M.dodge = function(mover)
  message.notify("Dodged " .. mover.name .. ". " .. M.show_inventory())
end

--- player was hit by something
---@param attacker Entity
---@param row integer
---@param col integer
M.hit_by = function(attacker, row, col)
  -- test dodge success
  if M.action_success(M.dodge_rate, 0, attacker.hit_rate, M.dodge_threshold) then
    buffer.highlight_cursor(defs.cursor_dodge_highlight)
    M.dodge(attacker)
  else
    state.inventory.health = state.inventory.health - attacker.damage
    if state.inventory.health <= 0 then
      -- TODO: fix not ending game when we die
      M.alive = false
      message.notify("YOU DIED " .. M.show_inventory())
      local items = state.inventory.items
      table.insert(items, state.inventory.weapon_slot)
      state.corpse = { row = row, col = col, items = items }
      buffer.set_entity_at_cell(row, col, defs.new_player_corpse(row, col))
    else
      -- TODO: hit player highlight not working
      -- highlight is set, but cursor overrides it
      buffer.highlight_cursor(defs.cursor_hit_highlight)
      buffer.highlight_hit(attacker.row, attacker.col, defs.hit_by_highlight, 200)
      message.notify("Hurt by " .. attacker.name .. ". " .. M.show_inventory())
    end
  end
end

return M
