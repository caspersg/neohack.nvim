--- making decisions
---

---@class Decision
---@field parent Entity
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
  }
  parent.attributes.randomness = randomness
  setmetatable(instance, Decision)
  return instance
end

function Decision:inspect()
  return "randomness=" .. self.parent.attributes.randomness
end
function Decision:attributes()
  return {
    randomness = self.parent.attributes.randomness,
  }
end

return Decision
