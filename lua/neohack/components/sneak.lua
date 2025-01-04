--- ability to sneak
---

local state = require("neohack.state")
local chance = require("neohack.chance")
local attributes = require("neohack.attributes")

---@class Sneak
---@field parent Entity
---@field sneak_threshold number
---@field sneak_attribute number
local Sneak = {}
Sneak.__index = Sneak
Sneak.__name = "Sneak"

---comment
---@param parent Entity
---@return Sneak
function Sneak.new(parent)
  local instance = {
    parent = parent,

    sneak_threshold = 0.5,

    sneak_attribute = 0.5,
  }
  setmetatable(instance, Sneak)
  return instance
end

function Sneak:inspect()
  return "sneak_skill=" .. self:sneak_skill()
end
function Sneak:attributes()
  return { sneak_attribute = self.sneak_attribute }
end

--TODO: enemy sneaking

---comment
---@return number
function Sneak:sneak_skill()
  return self.sneak_attribute + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.vision, 0.7)
end

---comment
---comment
---@param target Sneak
---@return boolean
function Sneak:try_sneak(target)
  return chance.action_success(self:sneak_skill(), 0, target.parent.vision.vision, self.sneak_threshold)
end

return Sneak
