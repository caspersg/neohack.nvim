--- ability to fuse
---

local fuse = require("neohack.fuser")
local state = require("neohack.state")
local message = require("neohack.message")
local attributes = require("neohack.attribute_getters")
local utils = require("neohack.utils")

---@class Fuse
---@field parent Entity
---@field fuse_low_threshold number
---@field fuse_high_threshold number
local Fuse = {}
Fuse.__index = Fuse
Fuse.__name = "Fuse"

---comment
---@param parent Entity
---@return Fuse
function Fuse.new(parent)
  local instance = {
    parent = parent,

    fuse_low_threshold = 0.3,
    fuse_high_threshold = 0.8,
  }
  parent.attributes.fuse_attribute = 0.5
  setmetatable(instance, Fuse)
  return instance
end

function Fuse:inspect()
  return "fuse_skill=" .. self:fuse_skill()
end
function Fuse:attributes()
  return {
    fuse_attribute = self.parent.attributes.fuse_attribute,
  }
end

function Fuse:fuse_skill()
  return self.parent.attributes.fuse_attribute
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.randomness, 0.7)
end

---comment
---@param keys string[]
function Fuse:fuse(keys)
  local items = self.parent.inventory:retrieve_items(keys)
  if not items then
    return
  end
  local name = items[1].name
  message.debug("Fusing " .. name .. " and " .. items[2].name)

  -- got all items, fuse them
  ---@type Entity
  local new_item = items[1]
  for i = 2, #items do
    local latest =
      fuse.fuse_entities(new_item, items[i], self:fuse_skill(), self.fuse_low_threshold, self.fuse_high_threshold)
    if latest then
      new_item = latest
    end
  end
  message.action(self.parent, "fused a", new_item.name, "from " .. name .. " and " .. items[2].name)
  -- all other items disappear as part of fusing
  self.parent.inventory:pickup(new_item, true)
end

return Fuse
