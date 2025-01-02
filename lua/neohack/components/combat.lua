--- attacking, deflecting, and dodging
---

local message = require("neohack.message")
local state = require("neohack.state")
local chance = require("neohack.chance")
local constant_defs = require("neohack.constant_defs")

---@class Combat
---@field inventory Inventory
---@field health Health
---@field dodge_threshold number required to dodge
---@field hit_threshold number required to hit
---@field dodge_attribute number ability to dodge
---@field deflect_attribute number ability to deflect
---@field weapon_attribute number ability to hit
---@field default_weapon function<Entity>
local Combat = {}
Combat.__index = Combat
Combat.__name = "Combat"

---comment
---@param inventory Inventory
---@param health Health
---@param default_weapon function<Entity>
---@return Combat
function Combat.new(inventory, health, default_weapon)
  local instance = {
    -- components
    inventory = inventory,
    health = health,

    --thresholds
    dodge_threshold = 0.5,
    hit_threshold = 0.5,

    --attributes
    dodge_attribute = 0.5,
    deflect_attribute = 0.01,
    weapon_attribute = 0.5,

    --other
    default_weapon = default_weapon,
  }
  setmetatable(instance, Combat)
  return instance
end

---comment
---@param attacker Entity
function Combat:try_dodge(attacker)
  if chance.action_success(self:dodge_skill(), 0, attacker.hit_rate or 0, self.dodge_threshold) then
    message.notify("Dodged " .. attacker.name .. ".")
    return true
  else
    return false
  end
end

---comment
---@return number
function Combat:dodge_skill()
  return self.dodge_attribute
    + self.inventory:wear_effect(state.slot_types.feet, "randomness", 0.3)
    + self.inventory:wear_effect(state.slot_types.feet, "hit_rate", 0.2)
end

function Combat:deflect_skill()
  return self.deflect_attribute
    + self.inventory:wear_effect(state.slot_types.body, "durability", 0.4)
    + self.inventory:wear_effect(state.slot_types.left_hand, "durability", 0.3)
end

function Combat:weapon_skill()
  return self.weapon_attribute + self.inventory:wear_effect(state.slot_types.left_hand, "hit_rate", 0.7)
end

--- bounce off enemies, unless you kill them
---@param enemy Entity
---@return boolean true if enemy died
function Combat:try_hit_enemy(enemy)
  --TODO: extract slap so Entity can have combat
  local weapon = self.inventory:get_weapon() or self.default_weapon()
  -- message.notify("Attacking " .. enemy.name .. " with a " .. vim.inspect(weapon.name))
  if chance.action_success(self:weapon_skill(), weapon.hit_rate, enemy.vision, self.hit_threshold) then
    return self:hit_enemy_success(enemy, weapon)
  else
    enemy.hit_highlight = constant_defs.missing_highlight
    message.notify("Missed " .. enemy.name)
    return false
  end
end

---comment
---@param enemy Entity
---@param weapon Entity
---@return boolean true if enemy died
function Combat:hit_enemy_success(enemy, weapon)
  local damage = weapon.damage
  if weapon.durability <= 0 then
    damage = weapon.damage * 0.1
  end
  enemy.health.health = enemy.health.health - damage
  weapon.durability = weapon.durability - 1
  if weapon.durability <= 0 then
    message.notify("Broke " .. weapon.name)
  end
  if enemy:check_dead() then
    table.insert(state.bodies, enemy)
    message.notify("Killed " .. enemy.name .. " with a " .. weapon.name .. " for " .. damage)
    return true
  else
    enemy.hit_highlight = constant_defs.hitting_highlight
    message.notify("Hit " .. enemy.name .. " with a " .. weapon.name .. " for " .. damage)
    return false
  end
end

--- player was hit by something
---@param attacker Entity
---@param row integer
---@param col integer
---@return table the cursor highlight
function Combat:hit_by(attacker, row, col)
  -- test dodge success
  if self:try_dodge(attacker) then
    return constant_defs.cursor_dodge_highlight
  else
    local damage = attacker.damage - self:deflect_skill()
    -- message.notify("damage calc " .. self.health.health .. " " .. self.combat:deflect_skill() .. " " .. attacker.damage)
    if damage > 0 then
      self.health.health = self.health.health - damage
      -- TODO: hit player highlight not working
      -- highlight is set, but cursor overrides it
      -- view_buffer.highlight_hit(attacker.row, attacker.col, defs.hit_by_highlight, 200)
      message.notify("Hurt by " .. attacker.name .. " for " .. damage)

      self.health:check_dead()
      return constant_defs.cursor_hit_highlight
    else
      message.notify("Deflected " .. attacker.name)
      return constant_defs.cursor_dodge_highlight
    end
  end
end

return Combat
