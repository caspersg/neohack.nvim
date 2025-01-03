local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")
local Inventory = require("neohack.components.inventory")
local Combat = require("neohack.components.combat")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print
state.current_floor = 1
state.current_bufnr = 1
---@diagnostic disable-next-line: missing-fields
buffer.buffers[1] = {
  cells = { {}, {} },
}
local good_weapon = function()
  return { name = "long_sword", damage = 3, hit_rate = 1.5, durability = 10 }
end
local bad_weapon = function()
  return { name = "long_sword", damage = 3, hit_rate = 0.01, durability = 2 }
end
local entity = function(name)
  return {
    name = name,
    vision = 0.5,

    inventory = Inventory.new(),
    health = Health.new(10),
  }
end

describe("combat", function()
  describe("skills", function()
    it("dodge_skill", function()
      local weapon = bad_weapon
      local combat = Combat.new(entity("one"), weapon)
      eq(0.5, combat:dodge_skill())
    end)

    it("deflect_skill", function()
      local weapon = bad_weapon
      local combat = Combat.new(entity("one"), weapon)
      eq(0.01, combat:deflect_skill())
    end)

    it("weapon_skill", function()
      local weapon = bad_weapon
      local combat = Combat.new(entity("one"), weapon)
      eq(0.5, combat:weapon_skill())
    end)
  end)

  describe("try", function()
    it("try_weapon success", function()
      local weapon = good_weapon

      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)
      eq(true, one:try_weapon(two, weapon()))
    end)

    it("try_weapon failure", function()
      local weapon = bad_weapon

      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)
      eq(false, one:try_weapon(two, weapon()))
    end)

    it("try_dodge success", function()
      local weapon = bad_weapon
      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)

      eq(true, one:try_dodge(two, weapon()))
    end)

    it("try_dodge failure", function()
      local weapon = good_weapon
      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)

      eq(false, one:try_dodge(two, weapon()))
    end)

    it("try_damage_dealt success", function()
      local weapon = good_weapon
      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)

      local damage, success = one:try_damage_dealt(two, weapon())
      eq(true, success)
      eq(2.99, damage)
    end)

    it("try_damage_dealt failure", function()
      local weapon = bad_weapon
      local one = Combat.new(entity("one"), weapon)
      local two = Combat.new(entity("two"), weapon)

      local damage, success = one:try_damage_dealt(two, weapon())
      eq(false, success)
      eq(0, damage)
    end)
  end)

  it("apply durability", function()
    local weapon = bad_weapon
    local one = Combat.new(entity("one"), weapon)
    local a_weapon = weapon()
    local damage = one:apply_durability(10, a_weapon)
    eq(10, damage)
    eq(1, a_weapon.durability)

    local damage2 = one:apply_durability(10, a_weapon)
    eq(10, damage2)
    eq(0, a_weapon.durability)

    local damage3 = one:apply_durability(10, a_weapon)
    eq(0.30000000000000004441, damage3)
    eq(-1, a_weapon.durability)
  end)

  it("attack fail", function()
    local weapon = bad_weapon
    local one = Combat.new(entity("one"), weapon)
    local two = Combat.new(entity("two"), weapon)

    eq(false, one:attack(two))
  end)

  it("attack success", function()
    local weapon = good_weapon
    local one = Combat.new(entity("one"), weapon)
    local two = Combat.new(entity("two"), weapon)

    eq(true, one:attack(two))
  end)
end)
