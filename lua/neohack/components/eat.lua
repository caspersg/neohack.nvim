--- ability to sneak
---

local state = require("neohack.state")
local chance = require("neohack.chance")
local message = require("neohack.message")
local attributes = require("neohack.attribute_getters")

---@class Eat
---@field parent Entity
local Eat = {}
Eat.__index = Eat
Eat.__name = "Eat"

---comment
---@param parent Entity
---@return Eat
function Eat.new(parent)
  local instance = {
    parent = parent,
  }
  parent.attributes.eat_attribute = 0.1
  setmetatable(instance, Eat)
  return instance
end

function Eat:inspect()
  return "eat_skill=" .. self:eat_skill()
end
function Eat:attributes()
  return {
    eat_attribute = self.parent.attributes.eat_attribute,
  }
end

---comment
---@return number
function Eat:eat_skill()
  return self.parent.attributes.eat_attribute
    + self.parent.inventory:wear_effect(state.slot_types.body, attributes.randomness, 0.7)
end

---comment
---@param keys string[]
---@return boolean true if player died
function Eat:eat(keys)
  local items = self.parent.inventory:retrieve_items(keys)
  if not items then
    return false
  end
  local eat_skill = self:eat_skill()
  for _, item in ipairs(items) do
    if item then
      local loot = item.inventory:extract_all()
      if #loot > 0 then
        for _, loot_item in ipairs(loot) do
          message.action(self.parent, "threw up a", loot_item.name)
          self.parent.inventory:pickup(loot_item, true)
        end
      end

      local p = self.parent.attributes
      local i = item.attributes
      p.health = p.health + (i.health or 0) - chance.action_eat(eat_skill, 0.8, i.damage)
      -- TODO: make these changes revert after a timer
      p.view_attribute = p.view_attribute + chance.action_eat(eat_skill, 1, i.vision)
      p.dodge_attribute = p.dodge_attribute + chance.action_eat(eat_skill, 0.1, i.randomness)
      p.deflect_attribute = p.deflect_attribute + chance.action_eat(eat_skill, 0.1, i.durability)
      p.weapon_attribute = p.weapon_attribute + chance.action_eat(eat_skill, 0.05, i.hit_rate)
      p.search_attribute = p.search_attribute + chance.action_eat(eat_skill, 0.1, i.vision)
      p.sneak_attribute = p.sneak_attribute + chance.action_eat(eat_skill, 0.1, i.vision)
      p.fuse_attribute = p.fuse_attribute + chance.action_eat(eat_skill, 0.1, i.randomness)

      p.eat_attribute = p.eat_attribute + 0.01

      -- TODO what other affects could eating have?
      message.action(self.parent, "ate a", item.name, ". health:", p.health) --, vim.inspect(p.attributes))
      if self.parent.health:check_dead() then
        return true
      end
    end
  end
  return false
end

return Eat
