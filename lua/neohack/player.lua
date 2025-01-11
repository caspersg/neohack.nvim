--- player stuff
---

local Def = require("neohack.def")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local Entity = require("neohack.entity")
local view_buffer = require("neohack.view_buffer")
local constant_defs = require("neohack.constant_defs")

---@class Player: Entity
---@field handle_down function
---@field handle_up function
---@field attributes table<string, number>
local Player = setmetatable({}, { __index = Entity })
Player.__index = Player
Player.__name = "Player"
function Player.new()
  -- defaults for player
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
    spell = nil,
    view_distance = 10,
  }
  ---@class Player
  local instance = Entity.new(def, 0, 0)
  setmetatable(instance, Player)

  instance.attributes.dodge_attribute = 0.5
  instance.attributes.deflect_attribute = 0.05
  instance.attributes.weapon_attribute = 0.5

  ---@type function
  instance.handle_down = nil
  ---@type function
  instance.handle_up = nil

  return instance
end

---comment
function Player:player_sneak_move()
  local _, _, entity = buffer.get_under_cursor()
  if self.sneak:try_sneak(entity.sneak) then
    self.sneak.sneaking = true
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
    self:store_previous_position()
  elseif entity.type == Def.DefType.floor then
    -- do nothing
    self:store_previous_position()
  elseif entity.type == Def.DefType.friend then
    self:restore_previous_position()
    entity.attributes.health = entity.attributes.health + 0.5
    message.notify(self.name, "hugged", entity.name)
  elseif entity.type == Def.DefType.enemy then
    self:hit_enemy(row, col, entity)
  -- elseif entity.type == Def.DefType.terrain then
  --   -- bounce off terrain
  --   self:restore_previous_position()
  --   self:hit_terrain(row, col, entity)
  else -- assume other characters are terrain
    -- bounce off terrain
    self:restore_previous_position()
    --TODO: fix issue where cursor can keep skipping past terrain
    self:hit_terrain(row, col, entity)
  end

  -- self:store_previous_position()
  -- TODO: do we need to mark the player?
  -- mark the player position
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, constant_defs.player)
end

function Player:store_previous_position()
  message.debug("store_previous_position")
  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
end

function Player:restore_previous_position()
  message.debug("restore_previous_position")
  view_buffer.move_prev_cursor()
  self:set_position_from_cursor()
end

function Player:set_position_from_cursor()
  local cursor_row, cursor_col = buffer.get_under_cursor()
  self.movement.row = cursor_row
  self.movement.col = cursor_col
  -- message.notify("set position from cursor", cursor_row, cursor_col)
end

function Player:set_cursor_from_position()
  -- message.notify("set cursor from position", cursor_row, cursor_col)
  view_buffer.set_cursor(self.movement.row, self.movement.col)
end

--- bounce off enemies, unless you kill them
---@param row integer
---@param col integer
function Player:hit_enemy(row, col, enemy)
  if enemy then
    self.combat:attack(enemy.combat)
  end
end

--- bounce off terrain, optionally take damage
---@param row integer
---@param col integer
---@param terrain Entity
function Player:hit_terrain(row, col, terrain)
  -- TODO: no need to highlight the terrain that hit the player
  -- view_buffer.highlight_hit(row, col, constant_defs.hitting_highlight, 150)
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
  elseif terrain.attributes.damage then
    self:hit_by(terrain)
  else
    message.notify("Bumped a " .. terrain.name)
  end
end

function Player:eat_keys(keys)
  local died = self.eat:eat(keys)
  if died then
    self:died()
  end
end

--- player was hit by something
---@param attacker Entity
function Player:hit_by(attacker)
  -- local cursor_highlight = self.combat:hit_by(attacker)
  local hit = attacker.combat:attack(self.combat)
  if hit then
    buffer.highlight_cursor(constant_defs.cursor_hit_highlight)
  else
    buffer.highlight_cursor(constant_defs.cursor_dodge_highlight)
  end

  if self.health:check_dead() then
    self:died()
  end
end

function Player:inspect()
  return Entity.inspect(self) .. " turns:" .. state.turn_counter
end

function Player:died()
  local parts = {}
  for _, body in pairs(state.bodies) do
    table.insert(parts, body.name)
  end
  local bodies = table.concat(parts, " ")

  message.notify(self:inspect(), "\n", self.inventory:get_inventory(), "kills:", bodies)
  message.notify("YOU DIED")

  -- put the dead player's corpse at the current cursor location
  buffer.set_entity_at_cell(self.movement.row, self.movement.col, self)
end

return Player
