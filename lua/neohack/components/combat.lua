--- attacking, deflecting, and dodging
---

local message = require("neohack.message")

---@class Combat
---@field inventory Inventory
---@field health Health
local Combat = {}
Combat.__index = Combat
Combat.__name = "Combat"
function Combat.new(inventory, health)
  local instance = {

    ---@type Inventory
    inventory = inventory,

    --- health
    ---@type Health
    health = health,
  }
  setmetatable(instance, Combat)
  return instance
end

---comment
---@param attacker Entity
function Combat:dodge(attacker)
  message.notify("Dodged " .. attacker.name .. ".")
end

return Combat
