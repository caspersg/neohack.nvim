local M = {}

local message = require("neohack.message")

---comment
---@param skill number the actors skill
---@param advantage number some additional offset
---@param resistance number chance against
---@param threshold number required to succeed
---@return boolean
M.action_success = function(skill, advantage, resistance, threshold)
  -- random is either helpful or harmful
  local random = math.random() - 0.5
  local success_chance = skill + advantage - resistance + random
  message.notify(
    "action_success chance: "
      .. success_chance
      .. ", skill:"
      .. skill
      .. ", advantage: "
      .. advantage
      .. ", resistance: "
      .. resistance
      .. ", random: "
      .. random
      .. ", threshold: "
      .. threshold
  )
  return success_chance > threshold
end

return M
