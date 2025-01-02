--- attacking, deflecting, and dodging
---

local message = require("neohack.message")
local state = require("neohack.state")
local chance = require("neohack.chance")

---@class Combat
---@field inventory Inventory
---@field health Health
---@field dodge_threshold number required to dodge
---@field dodge_attribute number ability to dodge
---@field deflect_attribute number ability to deflect
local Combat = {}
Combat.__index = Combat
Combat.__name = "Combat"
function Combat.new(inventory, health)
  local instance = {
    -- components
    inventory = inventory,
    health = health,

    --thresholds
    dodge_threshold = 0.5,

    --attributes
    dodge_attribute = 0.5,
    deflect_attribute = 0.01,
  }
  setmetatable(instance, Combat)
  return instance
end

---comment
---@param attacker Entity
function Combat:try_dodge(attacker)
  if chance.action_success(self:dodge_skill(), 0, attacker.hit_rate or 0, self.dodge_threshold) then
    message.notify("Dodged " .. attacker.name .. ".")
    return true
  else
    return false
  end
end

---comment
---@return number
function Combat:dodge_skill()
  return self.dodge_attribute
    + self.inventory:wear_effect(state.slot_types.feet, "randomness", 0.3)
    + self.inventory:wear_effect(state.slot_types.feet, "hit_rate", 0.2)
end

function Combat:deflect_skill()
  return self.deflect_attribute
    + self.inventory:wear_effect(state.slot_types.body, "durability", 0.4)
    + self.inventory:wear_effect(state.slot_types.left_hand, "durability", 0.3)
end

return Combat
