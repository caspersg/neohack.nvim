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
local Decision = require("neohack.components.decision")
local utils = require("neohack.utils")
local Attributes = require("neohack.components.attributes")

---@class Entity
---@field movement Movement
---@field inventory Inventory
---@field health Health
---@field combat Combat
---@field sneak Sneak
---@field fuse Fuse
---@field eat Eat
---@field vision Vision
---@field decision Decision
---@field highlight_group Highlight|nil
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

  -- components
  instance.attributes = Attributes.new()
  instance.movement = Movement.new(instance, def.char, def.moves, row, col, def.block_vision, def.speed)
  instance.inventory = Inventory.new(instance)
  instance.health = Health.new(instance, def.health)
  instance.combat = Combat.new(instance, def.damage, def.durability, def.hit_rate, Entity.default_weapon)
  instance.sneak = Sneak.new(instance)
  instance.fuse = Fuse.new(instance)
  instance.eat = Eat.new(instance)
  instance.vision = Vision.new(instance, def.vision, def.view_distance)
  instance.speak = Speak.new(instance, def.spell)
  instance.decision = Decision.new(instance, def.randomness)

  -- must come last to include above attributes
  instance.highlight_group = highlight.create_entity_highlight(instance)
  return instance
end

---comment
---@return Entity
Entity.default_weapon = function()
  return Entity.new(constant_defs.slap, 0, 0)
end

function Entity:components()
  return {
    self.movement,
    self.health,
    self.combat,
    self.sneak,
    self.fuse,
    self.eat,
    self.vision,
    self.speak,
    self.decision,
    self.inventory,
    self.attributes,
  }
end

---comment
---@return table<string, any> all entity attributes
function Entity:get_attributes()
  ---@type table<string, any>
  local result = {
    name = self.name,
  }
  for _, component in ipairs(self:components()) do
    for key, value in utils.sorted_pairs(component:attributes()) do
      result[key] = value
    end
  end
  return result
end

---comment
---@return string description
function Entity:inspect()
  local result = "name=" .. self.name .. " "
  for _, component in ipairs(self:components()) do
    result = result .. component:inspect() .. " "
  end

  return result
  -- return self.movement.char
  --   .. ":"
  --   .. self.name
  --   .. " health:"
  --   .. (self.health.health or 0)
  --   .. " durability:"
  --   .. (self.combat.durability or 0)
  --   .. " damage:"
  --   .. (self.combat.damage or 0)
  --   .. " hit_rate:"
  --   .. (self.combat.hit_rate or 0)
  --   .. " randomness:"
  --   .. (self.decision.randomness or 0)
  --   .. " vision:"
  --   .. (self.vision.vision or 0)
  --   .. " inscription:"
  --   .. (self.speak.spell and self.speak.spell.inscription or "")
  --   .. "\n"
  --   .. " dodge:"
  --   .. self.combat:dodge_skill()
  --   .. " weapon:"
  --   .. self.combat:weapon_skill()
  --   .. " deflect:"
  --   .. self.combat:deflect_skill()
  --   .. " sneak:"
  --   .. self.sneak:sneak_skill()
  --   .. " fuse:"
  --   .. self.fuse:fuse_skill()
  --   .. " eat:"
  --   .. self.eat:eat_skill()
  --   .. " view distance:"
  --   .. self.vision:view_distance()
  --   .. " search:"
  --   .. self.vision:search_skill()
  --   .. "\n"
  --   .. self.inventory:get_inventory()
end

return Entity
