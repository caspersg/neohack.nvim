--- inventory entity component
---

local utils = require("neohack.utils")
local Def = require("neohack.def")
local defs = require("neohack.defs")
local state = require("neohack.state")
local message = require("neohack.message")
local buffer = require("neohack.buffer")

local Health = {}
Health.__index = Health
Health.__name = "Health"
--TODO: pass in health
function Health.new()
  local instance = {

    ---@type boolean is alive?
    alive = true,

    --- health
    ---@type number
    health = 10,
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
    -- TODO: get parent inventory
    message.notify("YOU DIED " .. state.player:get_inventory())
    local items = state.player.inventory:get_items()
    for _, item in ipairs(state.player.inventory.slots) do
      table.insert(items, item)
    end
    state.corpse = { row = row, col = col, items = items }
    buffer.set_entity_at_cell(row, col, defs.new_player_corpse(row, col))
    return true
  end
  return false
end

return Health
