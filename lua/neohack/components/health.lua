--- health and life
---

local constant_defs = require("neohack.constant_defs")
local Def = require("neohack.def")
local utils = require("neohack.utils")

---@class Health
---@field parent Entity
---@field alive boolean
local Health = {}
Health.__index = Health
Health.__name = "Health"
---comment
---@param parent Entity
---@param health number
---@return Health
function Health.new(parent, health)
  local instance = {
    parent = parent,

    alive = true,
  }
  parent.attributes.health = health
  setmetatable(instance, Health)
  return instance
end

function Health:inspect()
  return "health=" .. (self.parent.attributes.health or "")
end
function Health:attributes()
  return { health = self.parent.attributes.health }
end

function Health:is_dead()
  return not self.alive or self.parent.attributes.health <= 0
end

---comment
---@return boolean true if entity is now dead
function Health:check_dead()
  if self:is_dead() then
    self.alive = false
    self.parent.sneak.sneaking = false
    self:drop_corpse()
    return true
  end
  return false
end

function Health:drop_corpse()
  self.parent.movement.char = constant_defs.enemy_corpse
  if not utils.ends_with(self.parent.name, constant_defs.corpse_suffix) then
    self.parent.name = self.parent.name .. constant_defs.corpse_suffix
  end
  self.parent.type = Def.DefType.item
  self.parent.attributes.block_vision = false

  -- move worn items to inventory
  local items = self.parent.inventory:get_items()
  for _, item in pairs(self.parent.inventory.slots) do
    table.insert(items, item)
  end
  self.parent.inventory.items = items
  -- error("Dropping" .. vim.inspect(self.inventory.slots))
end

return Health
