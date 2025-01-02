--- attacking, deflecting, and dodging
---

local message = require("neohack.message")
local state = require("neohack.state")

---@class Combat
---@field inventory Inventory
---@field health Health
---@field dodge_threshold number required to dodge
---@field dodge_attribute number ability to dodge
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
  }
  setmetatable(instance, Combat)
  return instance
end

---comment
---@param attacker Entity
function Combat:dodge(attacker)
  message.notify("Dodged " .. attacker.name .. ".")
end

---comment
---@return number
function Combat:dodge_skill()
  return self.dodge_attribute
    + self.inventory:wear_effect(state.slot_types.feet, "randomness", 0.3)
    + self.inventory:wear_effect(state.slot_types.feet, "hit_rate", 0.2)
end

return Combat
