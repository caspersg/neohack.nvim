--- store all attributes
---

---@class Attributes
---Combat
---@field dodge_attribute number ability to dodge
---@field deflect_attribute number ability to deflect
---@field weapon_attribute number ability to hit
---@field damage number
---@field durability number
---@field hit_rate number
---@field hit_highlight string
---Decision
---@field randomness number
---@field target Entity?
---Eat
---@field eat_attribute number
---Fuse
---@field fuse_attribute number
---Health
---@field health number
---Movement
---@field scared number
---@field block_vision boolean
---@field speed number percentage of player speed eg 0.5 once every 2 player turns
---Sneak
---@field sneak_attribute number
---Vision
---@field view_attribute number
---@field search_attribute number
---@field vision number
local Attributes = {}
Attributes.__index = Attributes
Attributes.__name = "Attributes"

---comment
---@return Attributes
function Attributes.new()
  local instance = {
    -- this instances stores all attributes, but they are not set here
    -- each component sets the attributes it uses
  }
  setmetatable(instance, Attributes)
  return instance
end

function Attributes:inspect()
  return ""
end
function Attributes:attributes()
  return {}
end

return Attributes
