--- inventory entity component
---

local defs = require("neohack.defs")
local state = require("neohack.state")
local message = require("neohack.message")
local buffer = require("neohack.buffer")

---@class Health
---@field alive boolean
---@field health number
---@field inventory Inventory needed to handle death
local Health = {}
Health.__index = Health
Health.__name = "Health"
--TODO: pass in health
function Health.new(inventory, health)
  local instance = {

    ---@type boolean is alive?
    alive = true,

    --- health
    ---@type number
    health = health,

    ---@type Inventory
    inventory = inventory,
  }
  setmetatable(instance, Health)
  return instance
end

function Health:is_dead()
  return not self.alive or self.health <= 0
end

---comment
---@return boolean true if player is now dead
function Health:check_dead(row, col)
  if self:is_dead() then
    self.alive = false
    message.notify("YOU DIED")
    --TODO: make this work for enemies
    local items = self.inventory:get_items()
    for _, item in pairs(self.inventory.slots) do
      table.insert(items, item)
    end
    -- error("Dropping" .. vim.inspect(self.inventory.slots))
    state.corpse = { row = row, col = col, items = items }
    buffer.set_entity_at_cell(row, col, defs.new_player_corpse(row, col))
    return true
  end
  return false
end

return Health
