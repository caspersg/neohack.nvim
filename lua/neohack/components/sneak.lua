--- ability to sneak
---

local state = require("neohack.state")
local chance = require("neohack.chance")
local attributes = require("neohack.attribute_getters")
local buffer = require("neohack.buffer")
local Def = require("neohack.def")
local Move = require("neohack.move")
local message = require("neohack.message")

---@class Sneak
---@field parent Entity
---@field sneak_threshold number
---@field sneaking boolean
local Sneak = {}
Sneak.__index = Sneak
Sneak.__name = "Sneak"

---comment
---@param parent Entity
---@return Sneak
function Sneak.new(parent)
  local instance = {
    parent = parent,

    sneak_threshold = 0.5,

    sneaking = false,
  }
  parent.attributes.sneak_attribute = 0.5
  setmetatable(instance, Sneak)
  return instance
end

function Sneak:inspect()
  return "sneak_skill=" .. self:sneak_skill()
end
function Sneak:attributes()
  return { sneak_attribute = self.parent.attributes.sneak_attribute }
end

--TODO: enemy sneaking

---comment
---@return number
function Sneak:sneak_skill()
  return self.parent.attributes.sneak_attribute
    + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.vision, 0.7)
end

---comment
---comment
---@param target Sneak
---@return boolean
function Sneak:try_sneak(target)
  return chance.action_success(self:sneak_skill(), 0, target.parent.attributes.vision, self.sneak_threshold)
end

---pick pocket
---@param direction string
---@return boolean
function Sneak:pick(direction)
  local move = Move.directions[direction]
  if move == nil then
    message.debug(self.parent.name, "pick failed without direction")
    return false
  end
  local row, col = self.parent.movement.row, self.parent.movement.col
  local pick_row, pick_col = row + move.row, col + move.col
  local target = buffer.get_entity_at_pos(pick_row, pick_col)
  return self:pick_entity(target)
end

---comment
---@param target Entity
---@return boolean
function Sneak:pick_entity(target)
  if
    target
    and target.type ~= Def.DefType.floor
    and target.type ~= Def.DefType.terrain
    and target.type ~= Def.DefType.item
  then
    local sneak_bonus = self.sneaking and 0.4 or 0.0
    local success =
      chance.action_success(self:sneak_skill(), sneak_bonus, target.attributes.vision, self.sneak_threshold)
    if not success then
      message.notify(self.parent.name, "pick failed on", target.name)
      return true
    end
    local index = math.random(#target.inventory.items)
    local items = target.inventory:retrieve_items({ tostring(index) })
    if items and #items > 0 then
      local item = items[1]
      self.parent.inventory:pickup(item, true)
      message.notify(self.parent.name, "picked", item.name, "from", target.name)
    else
      message.notify(self.parent.name, "picked nothing from", target.name)
    end
    return true
  else
    message.debug(self.parent.name, "picked from non target")
    return false
  end
end

function Sneak:sneak_on()
  self.sneaking = true
  message.debug(self.parent.name, "sneaking")
  return true
end

function Sneak:sneak_off()
  self.sneaking = false
  message.debug(self.parent.name, "not sneaking")
  return true
end

return Sneak
