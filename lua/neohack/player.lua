--- player stuff
---

local Def = require("neohack.def")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")
local Entity = require("neohack.entity")
local view_buffer = require("neohack.vim.view_buffer")
local constant_defs = require("neohack.constant_defs")
local api = require("neohack.api")
local animate = require("neohack.animate")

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
    vision = 0.3,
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

  ---@type Highlight
  Player.cursor_hit_highlight = api.render.create_background_color("cursor_hit", { red = 143, green = 17, blue = 34 }) -- dark red bg
  ---@type Highlight
  Player.cursor_dodge_highlight =
    api.render.create_background_color("cursor_dodge", { red = 143, green = 93, blue = 17 }) -- dark orange bg

  return instance
end

---comment
function Player:player_sneak_move()
  local _, _, entity = buffer.get_under_cursor()
  if not entity.vision:can_see(self) then
    message.action(self, "sneaked past a", entity.name)
  else
    self:restore_previous_position()
    message.action(self, "sneaked failed on", entity.name)
  end

  -- ensure we stay on this position
  self:store_previous_position()
end

---comment
function Player:player_hit_move()
  -- player moves cursor, then bounces off. Other entities can check before the moves.
  -- So this is always different to other entities
  -- bounce is handled in during animations with handle_bounce

  local row, col, entity = buffer.get_under_cursor()
  if entity == nil then
    return
  end
  if entity.type == Def.DefType.item then
    -- do nothing
  elseif entity.type == Def.DefType.floor then
    -- do nothing
  elseif entity.type == Def.DefType.friend then
    entity.attributes.health = entity.attributes.health + 0.5
    message.action(self, "hugged", entity.name)
  elseif entity.type == Def.DefType.enemy then
    self:hit_enemy(row, col, entity)
  else -- assume other characters are terrain
    --TODO: fix issue where cursor can keep skipping past terrain
    self:hit_terrain(row, col, entity)
  end
end

function Player:store_previous_position()
  -- message.debug("store_previous_position")
  local prevRow, prevCol = api.cursor.get()
  state.prev_cursor = { row = prevRow, col = prevCol }
end

function Player:restore_previous_position()
  message.debug("restore_previous_position")
  local row, col = api.cursor.get()
  animate.bounce_cursor(row, col, state.prev_cursor.row, state.prev_cursor.col)
  api.cursor.set(state.prev_cursor.row, state.prev_cursor.col)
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
  api.cursor.set(self.movement.row, self.movement.col)
end

function Player:handle_bounce()
  -- ensure player always bounces off after animations
  local _, _, entity = buffer.get_under_cursor()
  if entity == nil then
    return
  end
  if entity.type ~= Def.DefType.floor and entity.type ~= Def.DefType.item then
    -- api.async.defer(function()
    state.player:restore_previous_position()
    -- message.action(self, "bounced off", entity.name)
    -- end, 50)
  else
    state.player:store_previous_position()
  end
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
    message.action(self, "Went down to " .. level)
  elseif terrain.name == "up" then
    local level = self:handle_up()
    if level then
      message.action(self, "Went up to " .. level)
    else
      message.action(self, "Up is blocked. On " .. state.current_level)
    end
  elseif terrain.attributes.damage then
    self:hit_by(terrain)
  else
    message.action(self, "Bumped a", terrain.name)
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
    api.cursor.highlight_cursor(Player.cursor_hit_highlight)
  else
    api.cursor.highlight_cursor(Player.cursor_dodge_highlight)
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

  message.notify_lines(self:inspect(), unpack(self.inventory:get_inventory()), "kills:", bodies)
  message.notify("YOU DIED")

  -- put the dead player's corpse at the current cursor location
  buffer.set_entity_at_cell(self.movement.row, self.movement.col, self)
end

return Player
