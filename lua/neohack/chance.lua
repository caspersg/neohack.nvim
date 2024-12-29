local M = {}

local message = require("neohack.message")
local state = require("neohack.state")

---comment
---@param skill number the actors skill
---@param advantage number some additional offset
---@param resistance number chance against
---@param threshold number required to succeed
---@return boolean
M.action_success = function(skill, advantage, resistance, threshold)
  -- random is either helpful or harmful
  local random = math.random() - 0.5
  local level_resistance = resistance + (state.current_floor * 0.1)
  local success_chance = skill + advantage - level_resistance + random
  -- message.notify(
  --   "action_success chance: "
  --     .. success_chance
  --     .. ", skill:"
  --     .. skill
  --     .. ", advantage: "
  --     .. advantage
  --     .. ", level_resistance: "
  --     .. level_resistance
  --     .. ", random: "
  --     .. random
  --     .. ", threshold: "
  --     .. threshold
  -- )
  return success_chance > threshold
end

--- Determine the highest threshold bucket met by an action's success chance
--- @param skill number the actor's skill
--- @param advantage number some additional offset
--- @param resistance number chance against
--- @param thresholds number[] array of thresholds to check
--- @return number | nil
M.action_success_bucket = function(skill, advantage, resistance, thresholds)
  -- Random is either helpful or harmful
  local random = math.random() - 0.5
  local success_chance = skill + advantage - resistance + random
  message.notify(
    "action_success chance: "
      .. success_chance
      .. ", skill: "
      .. skill
      .. ", advantage: "
      .. advantage
      .. ", resistance: "
      .. resistance
      .. ", random: "
      .. random
      .. ", thresholds: "
      .. table.concat(thresholds, ", ")
  )

  local highest_threshold_met = nil
  for _, threshold in ipairs(thresholds) do
    if success_chance > threshold then
      highest_threshold_met = threshold
    end
  end

  return highest_threshold_met
end

M.action_eat = function(eat_skill, advantage, item_attribute)
  local random = math.random()
  return item_attribute and (advantage * (eat_skill + random) * item_attribute) or 0
end

return M
