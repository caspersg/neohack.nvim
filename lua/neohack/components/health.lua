--- inventory entity component
---

local message = require("neohack.message")

---@class Health
---@field alive boolean
---@field health number
local Health = {}
Health.__index = Health
Health.__name = "Health"
function Health.new(health)
  local instance = {

    ---@type boolean is alive?
    alive = true,

    --- health
    ---@type number
    health = health,
  }
  setmetatable(instance, Health)
  return instance
end

function Health:is_dead()
  return not self.alive or self.health <= 0
end

---comment
---@return boolean true if player is now dead
function Health:check_dead()
  if self:is_dead() then
    self.alive = false
    message.notify("YOU DIED")
    return true
  end
  return false
end

return Health
