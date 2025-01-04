--- making decisions
---

---@class Decision
---@field parent Entity
---@field randomness number
local Decision = {}
Decision.__index = Decision
Decision.__name = "Decision"

---comment
---@param parent Entity
---@param randomness number
---@return Decision
function Decision.new(parent, randomness)
  local instance = {
    parent = parent,

    randomness = randomness,
  }
  setmetatable(instance, Decision)
  return instance
end

function Decision:inspect()
  return "randomness=" .. self.randomness
end
function Decision:attributes()
  return {
    randomness = self.randomness,
  }
end

return Decision
