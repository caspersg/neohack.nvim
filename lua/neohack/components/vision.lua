--- ability to sneak
---

local state = require("neohack.state")
local attributes = require("neohack.attribute_getters")
local message = require("neohack.message")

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
---@param view_attribute number
---@return Vision
function Vision.new(parent, vision_attribute, view_attribute)
  local instance = {
    parent = parent,

    corpse_threshold = 0.5,
    search_threshold = 0.5,
  }
  --TODO: simplify to a single attribute
  parent.attributes.view_attribute = view_attribute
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
    .. (self.parent.attributes.vision or "")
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
  local base_distance = self.parent.attributes.view_attribute or 1
  -- message.notify(self.parent.name, "view_distance=", base_distance)
  return base_distance
    + self.parent.inventory:wear_effect(state.slot_types.head, attributes.vision, 4)
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.vision, 4)
end

---comment
---@param entity Entity
function Vision:can_see(entity)
  -- assumes within view distance, map.is_entity_visible determines that
  local is_sneaking = entity.sneak.sneaking
  if is_sneaking and entity.sneak:try_sneak(self.parent.sneak) then
    return false
  end
  return true
end

return Vision
