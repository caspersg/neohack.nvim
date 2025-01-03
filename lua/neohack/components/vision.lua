--- ability to sneak
---

local state = require("neohack.state")
local attributes = require("neohack.attributes")

---@class Vision
---@field parent Entity
---@field search_threshold number
---@field corpse_threshold number
---@field view_attribute number
---@field search_attribute number
---@field vision number
local Vision = {}
Vision.__index = Vision
Vision.__name = "Vision"

---comment
---@param parent Entity
---@param vision_attribute number
---@return Vision
function Vision.new(parent, vision_attribute)
  local instance = {
    parent = parent,

    corpse_threshold = 0.5,
    search_threshold = 0.5,

    view_attribute = 10,
    search_attribute = 0.5,
    vision = vision_attribute,
  }
  setmetatable(instance, Vision)
  return instance
end

---comment
---@return number
function Vision:search_skill()
  return self.search_attribute + self.parent.inventory:wear_effect(state.slot_types.head, attributes.vision, 0.7)
end

---comment
---@return number
function Vision:view_distance()
  return self.view_attribute
    + self.parent.inventory:wear_effect(state.slot_types.head, attributes.vision, 4)
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.vision, 4)
end

return Vision
