--- attacking, deflecting, and dodging
---

local message = require("neohack.message")
local state = require("neohack.state")
local chance = require("neohack.chance")
local constant_defs = require("neohack.constant_defs")
local attributes = require("neohack.attribute_getters")
local animate = require("neohack.animate")
local Def = require("neohack.def")
local api = require("neohack.api")
local highlight = require("neohack.highlight")

---@class Combat
---@field parent Entity
---@field dodge_threshold number required to dodge
---@field hit_threshold number required to hit
---@field default_weapon function<Entity>
local Combat = {}
Combat.__index = Combat
Combat.__name = "Combat"

---comment
---@param parent Entity
---@param default_weapon function<Entity>
---@return Combat
function Combat.new(parent, damage, durability, hit_rate, default_weapon)
  local instance = {
    -- the parent Entity
    parent = parent,

    --thresholds
    dodge_threshold = 0.5,
    hit_threshold = 0.5,

    --other
    default_weapon = default_weapon,
  }
  --as an attacker attributes
  --TODO: generate these for enemies
  parent.attributes.dodge_attribute = 0.1
  parent.attributes.deflect_attribute = 0.01
  parent.attributes.weapon_attribute = 0.1
  --as a weapon attribute
  parent.attributes.hit_rate = hit_rate
  parent.attributes.damage = damage
  parent.attributes.durability = durability

  --status
  parent.attributes.hit_highlight = nil

  setmetatable(instance, Combat)
  return instance
end

function Combat:inspect()
  return "durability="
    .. (self.parent.attributes.durability or "")
    .. " damage="
    .. (self.parent.attributes.damage or "")
    .. " weapon_damage="
    .. (self:get_weapon().attributes.damage or "")
    .. " hit_rate="
    .. (self.parent.attributes.hit_rate or "")
    .. " dodge_skill="
    .. self:dodge_skill()
    .. " weapon_skill="
    .. self:weapon_skill()
    .. " deflect_skill="
    .. self:deflect_skill()
end
function Combat:attributes()
  return {
    durability = self.parent.attributes.durability,
    damage = self.parent.attributes.damage,
    hit_rate = self.parent.attributes.hit_rate,
    dodge_attribute = self.parent.attributes.dodge_attribute,
    weapon_attribute = self.parent.attributes.weapon_attribute,
    deflect_attribute = self.parent.attributes.deflect_attribute,
  }
end

-- --TODO: deprecated
-- ---comment
-- ---@param attacker Entity
-- function Combat:_try_dodge(attacker)
--   if chance.action_success(self:dodge_skill(), 0, attacker.hit_rate or 0, self.dodge_threshold) then
--     message.notify(self.parent.name .. " dodged " .. attacker.name .. ".")
--     return true
--   else
--     return false
--   end
-- end

---comment
---@return number
function Combat:dodge_skill()
  return self.parent.attributes.dodge_attribute
    + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.randomness, 0.15)
    + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.hit_rate, 0.15)
end

function Combat:deflect_skill()
  return self.parent.attributes.deflect_attribute
    + self.parent.inventory:wear_effect(state.slot_types.body, attributes.durability, 0.08)
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.durability, 0.05)
end

function Combat:weapon_skill()
  return self.parent.attributes.weapon_attribute
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.hit_rate, 0.7)
end

---comment
---@param target Combat
---@param weapon Entity
---@return boolean
function Combat:try_weapon(target, weapon)
  return chance.action_success(
    self:weapon_skill(),
    weapon.attributes.hit_rate,
    target.parent.attributes.vision,
    self.hit_threshold
  )
end

---comment
---@param weapon Entity
---@return boolean
function Combat:try_dodge(weapon)
  return chance.action_success(
    self:dodge_skill(),
    self.parent.attributes.vision,
    weapon.attributes.hit_rate or 0,
    self.dodge_threshold
  )
end

---comment
---@param target Combat
---@param weapon Entity
---@return integer damage
---@return boolean true if any damage was dealt
function Combat:try_damage_dealt(target, weapon)
  --TODO: test sneak to avoid being seen

  local weapon_success = self:try_weapon(target, weapon)
  if not weapon_success then
    message.notify(self.parent.name .. " missed " .. target.parent.name)
    return 0, false
  end

  local dodge_success = target:try_dodge(weapon)
  if dodge_success then
    local dodged = target:dodge(self)
    if dodged then
      return 0, false
    end
  end

  local damage = weapon.attributes.damage - target:deflect_skill()
  if damage <= 0 then
    message.notify(target.parent.name .. " deflected " .. self.parent.name)
    return 0, false
  end

  return damage, true
end

---comment
---@param attacker Combat
function Combat:dodge(attacker)
  local floor = self.parent.movement:find_floor(false)
  if not floor then
    message.debug(self.parent.name, "has no space to dodge")
    return false
  end
  if self.parent.type ~= Def.DefType.player then
    api.cursor.set(floor.movement.row, floor.movement.col)
  end
  self.parent.movement:move_to(floor.movement.row, floor.movement.col)
  message.notify(self.parent.name .. " dodged " .. attacker.parent.name .. ".")
  return true
end

---comment
---@param target Combat
function Combat:apply_highlights(target)
  self.hit_highlight = highlight.hitting_highlight
end

---comment
---@param damage number
---@param weapon Entity
---@return number damage
function Combat:apply_durability(damage, weapon)
  if weapon.attributes.durability <= 0 then
    damage = damage * 0.1
  end
  weapon.attributes.durability = weapon.attributes.durability - 1
  if weapon.attributes.durability <= 0 then
    message.notify(self.parent.name .. " broke " .. weapon.name)
  end
  return damage
end

---comment
---@param damage number
---@param target Combat
---@param weapon Entity
function Combat:apply_damage(damage, target, weapon)
  target.parent.attributes.health = target.parent.attributes.health - damage
  if target.parent.health:check_dead() then
    table.insert(state.bodies, target)
    message.notify(
      self.parent.name .. " killed " .. target.parent.name .. " with a " .. weapon.name .. " for " .. damage
    )
  else
    message.notify(self.parent.name .. " hit " .. target.parent.name .. " with a " .. weapon.name .. " for " .. damage)
  end
end

---comment
---@return Entity
function Combat:get_weapon()
  return self.parent.inventory:get_weapon() or self.default_weapon()
end

---comment
---@param target Combat
---@return boolean if damage was dealth
function Combat:attack(target)
  --the target will target the attacker
  target.parent.attributes.target = self.parent
  -- if attacking, then it should be the target
  self.parent.attributes.target = target.parent
  local weapon = self:get_weapon()

  if self.parent.type ~= Def.DefType.terrain then
    animate.attack(self.parent, target.parent)
  end

  local damage, dealt = self:try_damage_dealt(target, weapon)
  if not dealt then
    self.hit_highlight = highlight.missing_highlight
    return false
  end

  -- damage dealt
  self:apply_highlights(target)
  damage = self:apply_durability(damage, weapon)
  self:apply_damage(damage, target, weapon)
  return true
end

return Combat
