--- player stuff
---

local Def = require("neohack.def")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local Entity = require("neohack.entity")
local view_buffer = require("neohack.view_buffer")
local utils = require("neohack.utils")
local constant_defs = require("neohack.constant_defs")

local default_attributes = {}

---@class Player: Entity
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
  if self.sneak:try_sneak(entity.sneak) then
    message.notify("Sneaked past a " .. entity.name)
  else
    self:restore_previous_position()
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
    self:restore_previous_position()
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

function Player:restore_previous_position()
  view_buffer.move_prev_cursor()
  self:set_position_from_cursor()
end

--TODO: when does the cursor need to be moved based on the entity? ie in the other direction
---updates the entity position based on the cursor
function Player:set_position_from_cursor()
  local cursor_row, cursor_col = buffer.get_under_cursor()
  self.movement.row = cursor_row
  self.movement.col = cursor_col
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
      self:restore_previous_position()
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
  self:restore_previous_position()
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
  elseif terrain.combat.damage then
    self:hit_by(terrain, state.prev_cursor.row, state.prev_cursor.col)
  else
    message.notify("Bumped a " .. terrain.name)
  end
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

function Player:eat_keys(keys)
  local died = self.eat:eat(keys)
  if died then
    local row, col = buffer.get_under_cursor()
    self:died(row, col)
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

function Player:get_attributes()
  return Entity.get_attributes(self) .. " turns:" .. state.turn_counter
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
