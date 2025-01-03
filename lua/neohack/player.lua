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
local utils = require("neohack.utils")
local Inventory = require("neohack.components.inventory")
local Health = require("neohack.components.health")
local Combat = require("neohack.components.combat")
local constant_defs = require("neohack.constant_defs")

local default_attributes = {
  ---@type integer how far player can see
  view_distance = 10,
  ---@type number player ability to search
  search_skill = 0.5,
  ---@type number player ability to sneak
  sneak_skill = 0.5,
  ---@type number player ability to fuse
  fuse_skill = 0.5,
  ---@type number player ability to eat
  eat_skill = 0.1,
}

---@class Player: Entity
---@field corpse_threshold number
---@field search_threshold number
---@field sneak_threshold number
---@field fuse_low_threshold number
---@field fuse_high_threshold number
---@field handle_down function
---@field handle_up function
---@field attributes table<string, number>
local Player = setmetatable({}, { __index = Entity })
Player.__index = Player
Player.__name = "Player"
function Player.new()
  local def = {
    type = Def.DefType.player,
    block_vision = false,
    char = constant_defs.player,
    name = "player",
    health = 10,
    durability = 20,
    damage = 1,
    hit_rate = 0.5,
    moves = nil,
    randomness = 0.01,
    vision = 0.5,
    inscription = nil,
  }
  ---@class Player
  local instance = Entity.new(def, 0, 0)
  setmetatable(instance, Player)

  ---@type number required to search a corpse
  instance.corpse_threshold = 0.5
  ---@type number required to search the map
  instance.search_threshold = 0.5
  ---@type number required to sneak
  instance.sneak_threshold = 0.5
  ---@type number player ability to sneak
  instance.fuse_low_threshold = 0.3
  ---@type number player ability to sneak
  instance.fuse_high_threshold = 0.8

  ---@type function
  instance.handle_down = nil
  ---@type function
  instance.handle_up = nil

  instance.attributes = utils.table_deep_copy(default_attributes)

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
  if entity.type == Def.DefType.item then
    -- delete to pickup
    -- self:hit_item(row, col, defs.item_defs[curr])
  elseif entity.type == Def.DefType.floor then
    -- do nothing
  elseif entity.type == Def.DefType.friend then
    view_buffer.move_prev_cursor()
    entity.health.health = entity.health.health + 0.5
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
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, constant_defs.player)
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
    -- if not self.combat:try_hit_enemy(enemy) then
    self.combat:attack(enemy.combat)
    if not enemy.health:is_dead() then
      -- bounce if enemy didn't die
      view_buffer.move_prev_cursor()
    end
  end
end

--- bounce off terrain, optionally take damage
---@param row integer
---@param col integer
---@param terrain Entity
function Player:hit_terrain(row, col, terrain)
  view_buffer.highlight_hit(row, col, constant_defs.hitting_highlight, 150)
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
---@param keys string[]
function Player:fuse(keys)
  local items = self.inventory:retrieve_items(keys)
  if not items then
    return
  end
  message.notify("Fusing " .. vim.inspect(items))

  -- got all items, fuse them
  ---@type Entity
  local new_item = items[1]
  for i = 2, #items do
    local latest = fuse.fuse(new_item, items[i], self:fuse_skill(), self.fuse_low_threshold, self.fuse_high_threshold)
    if latest then
      new_item = latest
    end
  end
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
      message.notify("Looked at " .. item:get_attributes())
    end
  end
end

---pilfer/loot items out of the inventory of another item
---@param key string
function Player:pilfer(key)
  local lootables = self.inventory:retrieve_items({ key })
  if not lootables then
    return
  end
  for _, lootable in ipairs(lootables) do
    if lootable then
      local extracted = ""
      local loot = lootable.inventory:extract_all()
      for _, item in ipairs(loot) do
        self.inventory:pickup_item(item)
        extracted = extracted .. item.name .. " "
      end
      self.inventory:pickup_item(lootable)
      message.notify("Took", extracted, "from", lootable.name)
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
      local loot = item.inventory:extract_all()
      if #loot > 0 then
        for _, loot_item in ipairs(loot) do
          message.notify("Threw up a " .. loot_item.name)
          self.inventory:pickup_item(loot_item)
        end
      end

      local p = self
      p.health.health = p.health.health + (item.health.health or 0) - chance.action_eat(eat_skill, 0.8, item.damage)
      -- TODO: make these changes revert after a timer
      p.attributes.view_distance = p.attributes.view_distance + chance.action_eat(eat_skill, 1, item.vision)
      p.combat.dodge_attribute = p.combat.dodge_attribute + chance.action_eat(eat_skill, 0.1, item.randomness)
      p.combat.deflect_attribute = p.combat.deflect_attribute + chance.action_eat(eat_skill, 0.1, item.durability)
      p.combat.weapon_attribute = p.combat.weapon_attribute + chance.action_eat(eat_skill, 0.05, item.hit_rate)
      p.attributes.search_skill = p.attributes.search_skill + chance.action_eat(eat_skill, 0.1, item.vision)
      p.attributes.sneak_skill = p.attributes.sneak_skill + chance.action_eat(eat_skill, 0.1, item.vision)
      p.attributes.fuse_skill = p.attributes.fuse_skill + chance.action_eat(eat_skill, 0.1, item.randomness)

      p.attributes.eat_skill = p.attributes.eat_skill + 0.01

      -- TODO what other affects could eating have?
      message.notify("Ate a " .. item.name .. ". health:" .. p.health.health .. " " .. vim.inspect(p.attributes))
      local row, col = buffer.get_under_cursor()
      if self.health:check_dead() then
        self:died(row, col)
      end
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

--- player was hit by something
---@param attacker Entity
---@param row integer
---@param col integer
function Player:hit_by(attacker, row, col)
  -- local cursor_highlight = self.combat:hit_by(attacker)
  local hit = attacker.combat:attack(self.combat)
  if hit then
    buffer.highlight_cursor(constant_defs.cursor_hit_highlight)
  else
    buffer.highlight_cursor(constant_defs.cursor_dodge_highlight)
  end

  if self.health:check_dead() then
    self:died(row, col)
  end
end

function Player:view_distance()
  return self.attributes.view_distance
    + self.inventory:wear_effect(state.slot_types.head, "vision", 4)
    + self.inventory:wear_effect(state.slot_types.left_hand, "vision", 4)
end

function Player:search_skill()
  return self.attributes.search_skill + self.inventory:wear_effect(state.slot_types.head, "vision", 0.7)
end

function Player:sneak_skill()
  return self.attributes.sneak_skill + self.inventory:wear_effect(state.slot_types.feet, "vision", 0.7)
end

function Player:fuse_skill()
  return self.attributes.fuse_skill + self.inventory:wear_effect(state.slot_types.left_hand, "randomness", 0.7)
end

function Player:eat_skill()
  return self.attributes.eat_skill + self.inventory:wear_effect(state.slot_types.body, "randomness", 0.7)
end

function Player:get_attributes()
  return Entity.get_attributes(self)
    .. " turns:"
    .. state.turn_counter
    .. " view distance:"
    .. self:view_distance()
    .. " search:"
    .. self:search_skill()
    .. " sneak:"
    .. self:sneak_skill()
    .. " fuse:"
    .. self:fuse_skill()
    .. " eat:"
    .. self:eat_skill()
end

function Player:died(row, col)
  local parts = {}
  for _, body in pairs(state.bodies) do
    table.insert(parts, body.name)
  end
  local bodies = table.concat(parts, " ")

  message.notify(self:get_attributes(), "\n", self.inventory:get_inventory(), "kills:", bodies)
  message.notify("YOU DIED")

  -- put the dead player's corpse at the current cursor location
  buffer.set_entity_at_cell(row, col, self)
end

return Player
