local Def = require("neohack.def")
local Move = require("neohack.move")
local moves = require("neohack.moves")
local Inventory = require("neohack.components.inventory")
local Health = require("neohack.components.health")
local constant_defs = require("neohack.constant_defs")
local Combat = require("neohack.components.combat")
local Sneak = require("neohack.components.sneak")
local Fuse = require("neohack.components.fuse")
local Eat = require("neohack.components.eat")
local Vision = require("neohack.components.vision")

---@class Entity : Def
---@field row integer
---@field col integer
---@field visible boolean
---@field scared number
---@field seen boolean seen before by player
---@field highlight_group string
---@field inventory Inventory
---@field health Health
---@field combat Combat
---@field sneak Sneak
---@field fuse Fuse
---@field eat Eat
---@field vision Vision
local Entity = {} -- setmetatable({}, { __index = Def })
Entity.__index = Entity
Entity.__name = "Entity"

---comment
---@param def Def a def
---@param row integer
---@param col integer
---@return Entity
function Entity.new(def, row, col)
  ---@class Entity
  local instance = {}
  setmetatable(instance, Entity)
  -- from def
  instance.char = def.char
  instance.name = def.name
  instance.type = def.type

  -- TODO: extract
  instance.moves = def.moves
  instance.randomness = def.randomness
  instance.inscription = def.inscription

  -- TODO: extract
  instance.row = row
  instance.col = col
  instance.visible = true
  instance.scared = 0.01
  instance.seen = false

  -- components
  instance.inventory = Inventory.new()
  instance.health = Health.new(instance, def.health)
  instance.combat = Combat.new(instance, def.damage, def.durability, def.hit_rate, Entity.default_weapon)
  instance.sneak = Sneak.new(instance)
  instance.fuse = Fuse.new(instance)
  instance.eat = Eat.new(instance)
  instance.vision = Vision.new(instance, def.vision, def.block_vision)

  -- must come last to include above attributes
  instance.highlight_group = Entity.create_highlight(instance)
  return instance
end

---comment
---@return Entity
Entity.default_weapon = function()
  return Entity.new(constant_defs.slap, 0, 0)
end

---comment
---@param row integer
---@param col integer
---@return Move[] sorted moves sorted by closest, moves are still relative
function Entity:moves_by_distance(row, col)
  ---@type Move[]
  local moves_with_distances = {}
  for _, move in pairs(self.moves or moves.eight) do
    local distance = move.manhattan_distance(self.row + move.row, self.col + move.col, row, col)
    table.insert(moves_with_distances, Move.new({ dir = move.dir, row = move.row, col = move.col, dist = distance }))
  end
  table.sort(moves_with_distances, function(a, b)
    return a.dist < b.dist
  end)
  return moves_with_distances
end

Entity.item_highlight = "Directory"
Entity.enemy_highlight = "ErrorMsg"

Entity.create_highlight = function(instance)
  local colour = Entity.generate_colour(instance)
  local highlight_group = instance.name:gsub("[^%w]", "_")
  -- print("highlight_group", "'" .. highlight_group .. "'")
  vim.api.nvim_command("highlight " .. highlight_group .. " guifg=" .. colour)
  return highlight_group
end

--- Convert a number to a value between 0 and 255 for color calculation
--- @param num number
--- @return number
local function normalize(num, max_value)
  if not num then
    return 0
  end
  return math.floor((num / max_value) * 255)
end

--- Generate a color based on the values of a Def
--- @param entity Entity
--- @return string
Entity.generate_colour = function(entity)
  -- add type offsets
  local redOffset = 0
  local greenOffset = 0
  local blueOffset = 0
  if entity.type == Def.DefType.item then
    greenOffset = 60
    blueOffset = 20
    redOffset = -10
  elseif entity.type == Def.DefType.enemy then
    redOffset = 60
    blueOffset = 20
    greenOffset = -20
  elseif entity.type == Def.DefType.terrain then
    blueOffset = 60
    redOffset = 20
    greenOffset = 10
  end

  -- Normalize attributes to create RGB values
  local greenAmount = normalize(
    greenOffset + normalize(entity.health.health or 0, 10) + normalize(entity.combat.durability or 0, 10) * 0.4,
    255
  )
  local redAmount = normalize(
    redOffset + normalize(entity.combat.damage or 0, 10) + normalize(entity.combat.hit_rate or 1, 1) * 0.4,
    255
  )
  local blueAmount = normalize(
    blueOffset + normalize(entity.randomness or 0, 1) * 0.3 + normalize(entity.vision.vision or 10, 1) * 0.4,
    255
  )

  -- Calculate RGB values
  local red = math.min(255, redAmount)
  local green = math.min(255, greenAmount)
  local blue = math.min(255, blueAmount)

  -- Convert RGB to hex
  local color = string.format("#%02X%02X%02X", red, green, blue)
  return color
end

---comment
---@return string | nil
function Entity:get_highlight()
  return self.highlight_group
end

--TODO: deprecated
---comment
---@return boolean if entity is dead
function Entity:_check_dead()
  if self.health:is_dead() then
    self.char = constant_defs.enemy_corpse
    self.name = self.name .. "_corpse"
    self.type = Def.DefType.item
    self.vision.block_vision = false
    return true
  end
  return false
end

---comment
---@return string description
function Entity.get_attributes(self)
  --TODO: extract items to each components
  return self.char
    .. ":"
    .. self.name
    .. " health:"
    .. (self.health.health or 0)
    .. " durability:"
    .. (self.combat.durability or 0)
    .. " damage:"
    .. (self.combat.damage or 0)
    .. " hit_rate:"
    .. (self.combat.hit_rate or 0)
    .. " randomness:"
    .. (self.randomness or 0)
    .. " vision:"
    .. (self.vision.vision or 0)
    .. " inscription:"
    .. (self.inscription and self.inscription.inscription or "")
    .. "\n"
    .. " dodge:"
    .. self.combat:dodge_skill()
    .. " weapon:"
    .. self.combat:weapon_skill()
    .. " deflect:"
    .. self.combat:deflect_skill()
    .. " sneak:"
    .. self.sneak:sneak_skill()
    .. " fuse:"
    .. self.fuse:fuse_skill()
    .. " eat:"
    .. self.eat:eat_skill()
    .. " view distance:"
    .. self.vision:view_distance()
    .. " search:"
    .. self.vision:search_skill()
    .. "\n"
    .. self.inventory:get_inventory()
end

return Entity
