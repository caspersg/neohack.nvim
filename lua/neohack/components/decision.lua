--- making decisions Entity AI
---

local Def = require("neohack.def")
local message = require("neohack.message")
local state = require("neohack.state")
local move = require("neohack.move")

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

---what is the target relative to self? DefType are normally relative to the player
---@param target Entity
---@return string
function Decision:target_type(target)
  if self.parent.type == Def.DefType.enemy then
    if
      target.type == Def.DefType.friend
      or target.type == Def.DefType.player
      or target.type == Def.DefType.enemy -- enemies attack each other
    then
      return Def.DefType.enemy
      -- enemies have no friends
      -- elseif target.type == Def.DefType.enemy then
      --   return Def.DefType.friend
    end
  end
  return target.type
end

function Decision:choose_move()
  -- attack player
  if
    move.manhattan_distance(
      self.parent.movement.row,
      self.parent.movement.col,
      state.player.movement.row,
      state.player.movement.col
    ) <= 1
  then
    self.parent.combat:attack(state.player.combat)
    return
  end

  -- wear items
  if self.parent.inventory:fill_slots() then
    return
  end

  local enemies, items = state.scan_area(
    state.current_bufnr,
    self.parent.movement.row,
    self.parent.movement.col,
    1 -- only right next to
  )

  -- attack enemy
  if #enemies > 0 then
    for _, enemy in ipairs(enemies) do
      if enemy ~= self.parent then
        self.parent.combat:attack(enemy.combat)
        return
      end
    end
  end

  -- pickup nearby items
  if #items > 0 then
    --TODO: they shouldn't pick everything up
    self.parent.inventory:pickup_off_floor(items[1])
    return
  end

  -- move towards target
  local targets = state.get_visible_entities(state.current_bufnr, self.parent, self.parent.vision:view_distance())
  self:choose_target(targets)
  self.parent.movement:move_closer_to_target()
end

return Decision
