--- ability to sneak
---

local state = require("neohack.state")
local chance = require("neohack.chance")
local message = require("neohack.message")
local attributes = require("neohack.attributes")

---@class Eat
---@field parent Entity
---@field eat_attribute number
local Eat = {}
Eat.__index = Eat
Eat.__name = "Eat"

---comment
---@param parent Entity
---@return Eat
function Eat.new(parent)
  local instance = {
    parent = parent,

    eat_attribute = 0.1,
  }
  setmetatable(instance, Eat)
  return instance
end

function Eat:inspect()
  return "eat_skill=" .. self:eat_skill()
end
function Eat:attributes()
  return {
    eat_attribute = self.eat_attribute,
  }
end

---comment
---@return number
function Eat:eat_skill()
  return self.eat_attribute + self.parent.inventory:wear_effect(state.slot_types.body, attributes.randomness, 0.7)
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
          message.notify("Threw up a " .. loot_item.name)
          self.parent.inventory:pickup_item(loot_item)
        end
      end

      local p = self.parent
      p.health.health = p.health.health
        + (item.health.health or 0)
        - chance.action_eat(eat_skill, 0.8, item.combat.damage)
      -- TODO: make these changes revert after a timer
      p.vision.view_attribute = p.vision.view_attribute + chance.action_eat(eat_skill, 1, item.vision.vision)
      p.combat.dodge_attribute = p.combat.dodge_attribute + chance.action_eat(eat_skill, 0.1, item.decision.randomness)
      p.combat.deflect_attribute = p.combat.deflect_attribute
        + chance.action_eat(eat_skill, 0.1, item.combat.durability)
      p.combat.weapon_attribute = p.combat.weapon_attribute + chance.action_eat(eat_skill, 0.05, item.combat.hit_rate)
      p.vision.search_attribute = p.vision.search_attribute + chance.action_eat(eat_skill, 0.1, item.vision.vision)
      p.sneak.sneak_attribute = p.sneak.sneak_attribute + chance.action_eat(eat_skill, 0.1, item.vision.vision)
      p.fuse.fuse_attribute = p.fuse.fuse_attribute + chance.action_eat(eat_skill, 0.1, item.decision.randomness)

      self.eat_attribute = self.eat_attribute + 0.01

      -- TODO what other affects could eating have?
      message.notify("Ate a", item.name, ". health:", p.health.health) --, vim.inspect(p.attributes))
      if self.parent.health:check_dead() then
        return true
      end
    end
  end
  return false
end

return Eat
