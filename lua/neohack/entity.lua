local Inventory = require("neohack.components.inventory")
local Health = require("neohack.components.health")
local constant_defs = require("neohack.constant_defs")
local Combat = require("neohack.components.combat")
local Sneak = require("neohack.components.sneak")
local Fuse = require("neohack.components.fuse")
local Eat = require("neohack.components.eat")
local Vision = require("neohack.components.vision")
local Movement = require("neohack.components.movement")
local highlight = require("neohack.highlight")
local Speak = require("neohack.components.speak")

---@class Entity
---@field movement Movement
---@field inventory Inventory
---@field health Health
---@field combat Combat
---@field sneak Sneak
---@field fuse Fuse
---@field eat Eat
---@field vision Vision
---@field highlight_group string
local Entity = {}
Entity.__index = Entity
Entity.__name = "Entity"

---comment
---@param def Def the template to base this entity on
---@param row integer
---@param col integer
---@return Entity
function Entity.new(def, row, col)
  ---@class Entity
  local instance = {}
  setmetatable(instance, Entity)
  -- from def
  instance.name = def.name
  instance.type = def.type

  -- TODO: extract
  instance.randomness = def.randomness
  instance.inscription = def.inscription

  -- components
  instance.movement = Movement.new(instance, def.char, def.moves, row, col, def.block_vision)
  instance.inventory = Inventory.new()
  instance.health = Health.new(instance, def.health)
  instance.combat = Combat.new(instance, def.damage, def.durability, def.hit_rate, Entity.default_weapon)
  instance.sneak = Sneak.new(instance)
  instance.fuse = Fuse.new(instance)
  instance.eat = Eat.new(instance)
  instance.vision = Vision.new(instance, def.vision)
  instance.speak = Speak.new(instance)

  -- must come last to include above attributes
  instance.highlight_group = highlight.create_highlight(instance)
  return instance
end

---comment
---@return Entity
Entity.default_weapon = function()
  return Entity.new(constant_defs.slap, 0, 0)
end

---comment
---@return string description
function Entity.get_attributes(self)
  --TODO: extract items to each components
  return self.movement.char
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
