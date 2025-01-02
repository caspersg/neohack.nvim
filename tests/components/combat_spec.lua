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
  return { name = "long_sword", damage = 3, hit_rate = 0.01, durability = 10 }
end
local entity = function(name)
  return { name = name, health = 10, vision = 0.5 }
end

describe("combat", function()
  it("try_weapon success", function()
    local weapon = good_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)

    local one = Combat.new(entity("one"), inventory, health, weapon)
    local two = Combat.new(entity("two"), inventory, health, weapon)
    eq(true, one:try_weapon(two, weapon()))
  end)

  it("try_weapon failure", function()
    local weapon = bad_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)

    local one = Combat.new(entity("one"), inventory, health, weapon)
    local two = Combat.new(entity("two"), inventory, health, weapon)
    eq(false, one:try_weapon(two, weapon()))
  end)

  it("try_dodge", function()
    local weapon = bad_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)
    local one = Combat.new(entity("one"), inventory, health, weapon)
    local two = Combat.new(entity("two"), inventory, health, weapon)

    eq(false, one:try_dodge(two, weapon()))
  end)

  it("dodge_skill", function()
    local weapon = bad_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)
    local combat = Combat.new(entity("one"), inventory, health, weapon)

    eq(0.5, combat:dodge_skill())
  end)

  it("deflect_skill", function()
    local weapon = bad_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)
    local combat = Combat.new(entity("one"), inventory, health, weapon)

    eq(0.01, combat:deflect_skill())
  end)

  it("attack fail", function()
    local weapon = bad_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)
    local one = Combat.new(entity("one"), inventory, health, weapon)
    local two = Combat.new(entity("two"), inventory, health, weapon)

    eq(false, one:attack(two))
  end)

  it("attack success", function()
    local weapon = good_weapon
    local inventory = Inventory.new()
    local health = Health.new(10)
    local one = Combat.new(entity("one"), inventory, health, weapon)
    local two = Combat.new(entity("two"), inventory, health, weapon)

    eq(true, one:attack(two))
  end)
end)
