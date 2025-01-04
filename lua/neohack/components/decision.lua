--- making decisions Entity AI
---

local Def = require("neohack.def")
local message = require("neohack.message")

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

---comment
---@param visible_targets Entity[]
function Decision:find_target(visible_targets)
  --keep existing target, until not visible
  --TODO: or on a timer?
  local old_target = self.parent.attributes.target
  if old_target then
    for _, entity in ipairs(visible_targets) do
      if entity == old_target then
        return old_target
      end
    end
  end

  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.player and entity ~= self.parent then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.friend and entity ~= self.parent then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.item and entity ~= self.parent then
      return entity
    end
  end
  return nil
end

function Decision:choose_target(visible_targets)
  local targets = ""
  for _, entity in ipairs(visible_targets) do
    targets = targets .. entity.name .. " "
  end
  -- message.notify(self.parent.name, "available targets", targets)

  local target = self:find_target(visible_targets)
  self.parent.attributes.target = target
  -- message.notify(self.parent.name, "targeting", (target and target.name or "nothing"))
end

return Decision
