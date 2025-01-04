--- attacking, deflecting, and dodging
---

local message = require("neohack.message")
local state = require("neohack.state")
local chance = require("neohack.chance")
local constant_defs = require("neohack.constant_defs")
local attributes = require("neohack.attributes")

---@class Combat
---@field parent Entity
---@field dodge_threshold number required to dodge
---@field hit_threshold number required to hit
---@field dodge_attribute number ability to dodge
---@field deflect_attribute number ability to deflect
---@field weapon_attribute number ability to hit
---@field damage number
---@field durability number
---@field hit_rate number
---@field hit_highlight string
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

    --attributes
    dodge_attribute = 0.5,
    deflect_attribute = 0.01,
    weapon_attribute = 0.5,
    damage = damage,
    durability = durability,
    hit_rate = hit_rate,

    --status
    hit_highlight = nil,

    --other
    default_weapon = default_weapon,
  }
  setmetatable(instance, Combat)
  return instance
end

function Combat:inspect()
  return "durability="
    .. self.durability
    .. " damage="
    .. self.damage
    .. " hit_rate="
    .. self.hit_rate
    .. " dodge_skill="
    .. self:dodge_skill()
    .. " weapon_skill="
    .. self:weapon_skill()
    .. " deflect_skill="
    .. self:deflect_skill()
end
function Combat:attributes()
  return {
    durability = self.durability,
    damage = self.damage,
    hit_rate = self.hit_rate,
    dodge_attribute = self.dodge_attribute,
    weapon_attribute = self.weapon_attribute,
    deflect_attribute = self.deflect_attribute,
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
  return self.dodge_attribute
    + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.randomness, 0.3)
    + self.parent.inventory:wear_effect(state.slot_types.feet, attributes.hit_rate, 0.2)
end

function Combat:deflect_skill()
  return self.deflect_attribute
    + self.parent.inventory:wear_effect(state.slot_types.body, attributes.durability, 0.4)
    + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.durability, 0.3)
end

function Combat:weapon_skill()
  return self.weapon_attribute + self.parent.inventory:wear_effect(state.slot_types.left_hand, attributes.hit_rate, 0.7)
end

function Combat:try_weapon(target, weapon)
  return chance.action_success(
    self:weapon_skill(),
    weapon.combat.hit_rate,
    target.parent.vision.vision,
    self.hit_threshold
  )
end

function Combat:try_dodge(target, weapon)
  return chance.action_success(
    target:dodge_skill(),
    target.parent.vision.vision,
    weapon.combat.hit_rate or 0,
    target.dodge_threshold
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
    target.hit_highlight = constant_defs.missing_highlight
    message.notify(self.parent.name .. " missed " .. target.parent.name)
    return 0, false
  end

  local dodge_success = self:try_dodge(target, weapon)
  if dodge_success then
    message.notify(target.parent.name .. " dodged " .. self.parent.name .. ".")
    -- return constant_defs.cursor_dodge_highlight
    return 0, false
  end

  local damage = weapon.combat.damage - target:deflect_skill()
  if damage <= 0 then
    message.notify(target.parent.name .. " deflected " .. self.parent.name)
    -- return constant_defs.cursor_dodge_highlight
    return 0, false
  end

  return damage, true
end

---comment
---@param target Combat
function Combat:apply_highlights(target)
  -- TODO: hit player highlight not working
  -- highlight is set, but cursor overrides it
  -- view_buffer.highlight_hit(attacker.movement.row, attacker.movement.col, defs.hit_by_highlight, 200)
  target.hit_highlight = constant_defs.hurt_highlight
  self.hit_highlight = constant_defs.hitting_highlight
end

---comment
---@param damage number
---@param weapon Entity
---@return number damage
function Combat:apply_durability(damage, weapon)
  if weapon.combat.durability <= 0 then
    damage = damage * 0.1
  end
  weapon.combat.durability = weapon.combat.durability - 1
  if weapon.combat.durability <= 0 then
    message.notify(self.parent.name .. " broke " .. weapon.name)
  end
  return damage
end

---comment
---@param damage number
---@param target Combat
---@param weapon Entity
function Combat:apply_damage(damage, target, weapon)
  target.parent.health.health = target.parent.health.health - damage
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
---@param target Combat
function Combat:attack(target)
  local weapon = self.parent.inventory:get_weapon() or self.default_weapon()

  local damage, dealt = self:try_damage_dealt(target, weapon)
  if not dealt then
    return false
  end

  -- damage dealt
  self:apply_highlights(target)
  damage = self:apply_durability(damage, weapon)
  self:apply_damage(damage, target, weapon)
  return true
end

return Combat
