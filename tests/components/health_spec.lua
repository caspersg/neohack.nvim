local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")
local Inventory = require("neohack.components.inventory")
local defs = require("neohack.defs")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print
state.current_bufnr = 1
---@diagnostic disable-next-line: missing-fields
buffer.buffers[1] = {
  cells = { {}, {} },
}

describe("health", function()
  it("is_dead", function()
    local inventory = Inventory.new()
    local health = Health.new(inventory, 10)

    eq(false, health:is_dead())

    health.health = 0
    eq(true, health:is_dead())

    health.health = 10
    health.alive = false
    eq(true, health:is_dead())
  end)

  it("check_dead", function()
    local inventory = Inventory.new()
    local health = Health.new(inventory, 10)

    eq(0, #state.corpse.items)

    local one = defs.new_entity_from_char("$", 1, 1)
    local two = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(one)
    inventory:pickup(two)
    inventory:wear("coin", "right_hand")
    eq(1, #health.inventory.items)
    eq("coin", health.inventory.slots["r"].name)
    eq("body: feet: head: left_hand: right_hand:coin ", health.inventory:get_wearing())
    eq(false, health:check_dead(1, 1))

    health.health = 0
    eq(true, health:check_dead(1, 1))
    eq(2, #state.corpse.items)

    health.health = 10
    health.alive = false
    eq(true, health:check_dead(1, 1))
  end)
end)
