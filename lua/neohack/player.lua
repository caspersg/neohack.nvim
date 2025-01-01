--- player stuff
---

local fuse = require("neohack.fuse")
local Def = require("neohack.def")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local Entity = require("neohack.entity")
local chance = require("neohack.chance")
local view_buffer = require("neohack.view_buffer")
local Inventory = require("neohack.inventory")
local utils = require("neohack.utils")

local default_attributes = {
  ---@type integer how far player can see
  view_distance = 10,
  ---@type number player ability to  dodge attacks
  dodge_skill = 0.5,
  ---@type number player ability to hit
  weapon_skill = 0.5,
  ---@type number player ability to search
  search_skill = 0.5,
  ---@type number player ability to sneak
  sneak_skill = 0.5,
  ---@type number player ability to fuse
  fuse_skill = 0.5,
  ---@type number player ability to eat
  eat_skill = 0.1,
  ---@type number player ability to deflect
  deflect_skill = 0.01,
}

---@class Player : Entity
---@field inventory Inventory
---@field health number
-- local Player = setmetatable({}, { __index = Entity })
local Player = {}
Player.__index = Player
Player.__name = "Player"
function Player.new()
  local instance = {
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

    ---@type boolean is player alive?
    alive = true,
    --- player health
    ---@type number
    health = 10,

    attributes = utils.table_deep_copy(default_attributes),

    --- a stack of items, most recently picked up will be used
    ---@type Entity[]
    items = {},
    ---@type table<string, Entity> slot char to equipped item
    slots = {},
    --- list of dead bodies
    ---@type Entity[]
    bodies = {},
    inventory = Inventory.new(),
  }

  setmetatable(instance, Player)
  return instance
end

---comment
function Player:player_sneak_move()
  local _, _, entity = buffer.get_under_cursor()
  if chance.action_success(self:sneak_skill(), 0, entity.vision, self.sneak_threshold) then
    message.notify("Sneaked past a " .. entity.name)
  else
    view_buffer.move_prev_cursor()
    message.notify("Sneaked failed")
  end
  self:store_previous_position()
end

---comment
function Player:player_hit_move()
  local row, col, entity = buffer.get_under_cursor()
  -- TODO: refactor to put hit logic inside the entity
  if row == state.corpse.row and col == state.corpse.col then
    -- delete to pickup
    -- self:hit_corpse(row, col)
  elseif entity.type == Def.DefType.item then
    -- delete to pickup
    -- self:hit_item(row, col, defs.item_defs[curr])
  elseif entity.type == Def.DefType.floor then
    -- do nothing
  elseif entity.type == Def.DefType.friend then
    view_buffer.move_prev_cursor()
    entity.health = entity.health + 0.5
    message.notify("Hugged " .. entity.name)
  elseif entity.type == Def.DefType.enemy then
    self:hit_enemy(row, col)
  elseif entity.type == Def.DefType.terrain then
    self:hit_terrain(row, col, entity)
  else -- assume other characters are terrain
    self:hit_terrain(row, col, entity)
  end

  self:store_previous_position()
  -- TODO: do we need to mark the player?
  -- mark the player position
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.player)
end

function Player:store_previous_position()
  -- message.notify("store prev position")
  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
end

---comment
---@param entity Entity
---@return Entity | nil
function Player:enemy_drop_item(entity)
  local resistance = (entity.randomness and entity.randomness * 0.3) or 0
  if chance.action_success(self:search_skill(), 0.3, resistance, self.corpse_threshold) then
    return defs.new_random_item(nil, nil)
  else
    message.notify("Empty corpse.")
    return nil
  end
end

--- bounce off enemies, unless you kill them
---@param row integer
---@param col integer
function Player:hit_enemy(row, col)
  local enemy = buffer.get_entity_at_pos(row, col)
  if enemy then
    local weapon = self:get_weapon()
    -- message.notify("Attacking " .. enemy.name .. " with a " .. vim.inspect(weapon.name))
    if chance.action_success(self:weapon_skill(), weapon.hit_rate, enemy.vision, self.hit_threshold) then
      self:hit_enemy_success(enemy, weapon)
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
function Player:hit_enemy_success(enemy, weapon)
  local damage = weapon.damage
  if weapon.durability <= 0 then
    damage = weapon.damage * 0.1
  end
  enemy.health = enemy.health - damage
  if enemy:check_dead() then
    table.insert(self.bodies, enemy)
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
function Player:hit_terrain(row, col, terrain)
  view_buffer.highlight_hit(row, col, defs.hitting_highlight, 150)
  -- bounce off terrain
  view_buffer.move_prev_cursor()
  if terrain.name == "down" then
    local level = self:handle_down()
    message.notify("Went down to " .. level)
  elseif terrain.name == "up" then
    local level = self:handle_up()
    if level then
      message.notify("Went up to " .. level)
    else
      message.notify("Up is blocked. On " .. state.current_floor)
    end
  elseif terrain.damage then
    self:hit_by(terrain, state.prev_cursor.row, state.prev_cursor.col)
  else
    message.notify("Bumped a " .. terrain.name)
  end
end

---comment
---@return string
function Player:get_inventory()
  local parts = {}
  for _, body in pairs(self.bodies) do
    table.insert(parts, body.name)
  end
  local bodies = table.concat(parts, " ")
  local items_str = self.inventory:get_inventory_item_with_index()
  return "wearing: " .. self:get_wearing() .. "\nitems:\n" .. items_str .. "\nkills: " .. bodies
end

---comment
---@return Entity
function Player:get_weapon()
  return self.slots[state.slots.right_hand] or Entity.new(defs.slap, 0, 0)
end

function Player:get_wearing()
  local wearing = ""
  for name, char in utils.sorted_pairs(state.slots) do
    local item = self.slots[char]
    local item_name = item and item.name or ""
    wearing = wearing .. name .. ":" .. item_name .. " "
  end
  return wearing
end

---comment
---@param key string
---@param slot string either short or long, eg h or head
function Player:wear(key, slot)
  -- unwear the current item
  if #slot > 1 then
    -- handle slot name
    slot = state.slots[slot]
  end
  local current = self.slots[slot]
  if current then
    self.inventory:pickup_item(current)
    self.slots[slot] = nil
  end

  if key == "0" or key == "nothing" then
    return
  end
  local items = self.inventory:retrieve_items({ key })
  if items and items[1] then
    p.slots[slot] = items[1]
    message.notify("Wearing " .. items[1].name .. " on " .. state.slot_name(slot))
  else
    return
  end
end

---comment
---@param keys string[]
function Player:fuse(keys)
  local items = self.inventory:retrieve_items(keys)
  if not items then
    return
  end
  message.notify("Fusing " .. vim.inspect(items))

  -- got all items, fuse them
  local new_def = items[1]
  for i = 2, #items do
    local latest = fuse.fuse(new_def, items[i], self:fuse_skill(), self.fuse_low_threshold, self.fuse_high_threshold)
    if latest then
      new_def = latest
    end
  end
  local new_item = Entity.new(new_def, 0, 0)
  message.notify("Fused " .. table.concat(keys, " ") .. " into " .. new_item.name)
  self.inventory:pickup_item(new_item)
end

---comment
---@param key string
---@param new_name string
function Player:rename(key, new_name)
  local items = self.inventory:retrieve_items({ key })
  if not items then
    return
  end
  local item = items[1]
  message.notify("Renaming " .. item.name .. " to " .. new_name)
  item.name = new_name
  self.inventory:pickup_item(item)
end

---comment
---@param keys string[]
function Player:look(keys)
  for i, key in ipairs(keys) do
    if key == "0" or key == "self" then
      message.notify("Looked at self " .. self:get_attributes())
      table.remove(keys, i)
    end
  end
  local items = self.inventory:retrieve_items(keys)
  if not items then
    return
  end
  for _, item in ipairs(items) do
    if item then
      self.inventory:pickup_item(item)
      message.notify("Looked at " .. item:look())
    end
  end
end

---comment
---@param keys string[]
function Player:eat(keys)
  local items = self.inventory:retrieve_items(keys)
  if not items then
    return
  end
  local eat_skill = self:eat_skill()
  for _, item in ipairs(items) do
    if item then
      local p = self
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
      self:check_dead(row, col)
    end
  end
end

---comment
---@param keys string[]
function Player:drop(keys)
  local items = self.inventory:retrieve_items(keys)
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
function Player:dodge(mover)
  message.notify("Dodged " .. mover.name .. ".")
end

function Player:is_dead()
  return not self.alive or self.health <= 0
end

---comment
---@return boolean true if player is now dead
function Player:check_dead(row, col)
  if self:is_dead() then
    -- TODO: fix not ending game when we die
    self.alive = false
    message.notify("YOU DIED " .. self:get_inventory())
    local items = self.inventory:get_items()
    for _, item in ipairs(self.slots) do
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
function Player:hit_by(attacker, row, col)
  -- test dodge success
  if chance.action_success(self:dodge_skill(), 0, attacker.hit_rate or 0, self.dodge_threshold) then
    buffer.highlight_cursor(defs.cursor_dodge_highlight)
    self:dodge(attacker)
  else
    local damage = attacker.damage - self:deflect_skill()
    -- message.notify("damage calc " .. self.health .. " " .. self:deflect_skill() .. " " .. attacker.damage)
    if damage > 0 then
      self.health = self.health - damage
      -- TODO: hit player highlight not working
      -- highlight is set, but cursor overrides it
      buffer.highlight_cursor(defs.cursor_hit_highlight)
      view_buffer.highlight_hit(attacker.row, attacker.col, defs.hit_by_highlight, 200)
      message.notify("Hurt by " .. attacker.name .. " for " .. damage)

      self:check_dead(row, col)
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
function Player:wear_effect(slot, attribute, effectiveness)
  local item = self.slots[slot]
  return (item and item[attribute] or 0) * effectiveness
end

function Player:view_distance()
  return self.attributes.view_distance
    + self:wear_effect(state.slots.head, "vision", 4)
    + self:wear_effect(state.slots.left_hand, "vision", 4)
end

function Player:dodge_skill()
  return self.attributes.dodge_skill
    + self:wear_effect(state.slots.feet, "randomness", 0.3)
    + self:wear_effect(state.slots.feet, "hit_rate", 0.2)
end

function Player:weapon_skill()
  return self.attributes.weapon_skill + self:wear_effect(state.slots.left_hand, "hit_rate", 0.7)
end

function Player:search_skill()
  return self.attributes.search_skill + self:wear_effect(state.slots.head, "vision", 0.7)
end

function Player:sneak_skill()
  return self.attributes.sneak_skill + self:wear_effect(state.slots.feet, "vision", 0.7)
end

function Player:fuse_skill()
  return self.attributes.fuse_skill + self:wear_effect(state.slots.left_hand, "randomness", 0.7)
end

function Player:eat_skill()
  return self.attributes.eat_skill + self:wear_effect(state.slots.body, "randomness", 0.7)
end

function Player:deflect_skill()
  return self.attributes.deflect_skill
    + self:wear_effect(state.slots.body, "durability", 0.4)
    + self:wear_effect(state.slots.left_hand, "durability", 0.3)
end

function Player:get_attributes()
  return "health:"
    .. self.health
    .. " turns:"
    .. state.turn_counter
    .. " view distance:"
    .. self:view_distance()
    .. " dodge:"
    .. self:dodge_skill()
    .. " weapon:"
    .. self:weapon_skill()
    .. " search:"
    .. self:search_skill()
    .. " sneak:"
    .. self:sneak_skill()
    .. " fuse:"
    .. self:fuse_skill()
    .. " eat:"
    .. self:eat_skill()
    .. " deflect:"
    .. self:deflect_skill()
end

return Player
