--- ability to sneak
---

local state = require("neohack.state")
local attributes = require("neohack.attribute_getters")

---@class Vision
---@field parent Entity
---@field search_threshold number
---@field corpse_threshold number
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
  }
  --TODO: simplify to a single attribute
  parent.attributes.view_attribute = 10
  parent.attributes.search_attribute = 0.5
  parent.attributes.vision = vision_attribute
  setmetatable(instance, Vision)
  return instance
end

function Vision:inspect()
  return "view_distance="
    .. self:view_distance()
    .. " search_skill="
    .. self:search_skill()
    .. " vision="
    .. self.parent.attributes.vision
end
function Vision:attributes()
  return {
    view_attribute = self.parent.attributes.view_attribute,
    search_attribute = self.parent.attributes.search_attribute,
    vision = self.parent.attributes.vision,
  }
end

---comment
---@return number
function Vision:search_skill()
  return self.parent.attributes.search_attribute
    + self.parent.inventory:wear_effect(state.slot_types.head, attributes.vision, 0.7)
end

---comment
---@return number
function Vision:view_distance()
  return self.parent.attributes.view_attribute
    + self.parent.inventory:wear_effect(state.slot_types.head, attributes.vision, 4)
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.vision, 4)
end

return Vision
