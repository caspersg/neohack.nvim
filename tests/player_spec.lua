local Player = require("neohack.player")
local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local defs = require("neohack.defs")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print
state.current_bufnr = 1
---@diagnostic disable-next-line: missing-fields
buffer.buffers[1] = {
  cells = { {} },
}

describe("health", function()
  local player = Player.new()
  it("is_dead", function()
    eq(false, player.health:is_dead())

    player.health.health = 0
    eq(true, player.health:is_dead())

    player.health.health = 10
    player.health.alive = false
    eq(true, player.health:is_dead())
  end)
end)

describe("corpse", function()
  it("drop_corpse", function()
    eq(0, #state.corpse.items)

    local player = Player.new()

    local one = defs.new_entity_from_char("$", 1, 1)
    local two = defs.new_entity_from_char("!", 1, 1)
    player.inventory:pickup(one)
    player.inventory:pickup(two)
    player.inventory:wear("coin", "right_hand")
    eq(1, #player.inventory.items)
    eq("coin", player.inventory.slots["r"].name)
    eq("body: feet: head: left_hand: right_hand:coin ", player.inventory:get_wearing())
    eq(false, player.health:check_dead())

    player.health.health = 0
    eq(true, player.health:check_dead())
    player:drop_corpse(1, 1)
    eq(2, #state.corpse.items)

    player.health.health = 10
    player.health.alive = false
    eq(true, player.health:check_dead())
  end)
end)

describe("inventory", function()
  local player = Player.new()
  it("get_inventory", function()
    eq("wearing: body: feet: head: left_hand: right_hand: \nitems:\n", player.inventory:get_inventory())
  end)

  it("get_weapon", function()
    eq(nil, player.inventory:get_weapon())
  end)
end)

describe("attributes", function()
  local player = Player.new()
  it("defaults", function()
    eq(0, player.inventory:wear_effect(state.slot_types.head, "vision", 4))
    eq(10, player:view_distance())
    eq(0.5, player.combat:dodge_skill())
    eq(0.5, player.combat:weapon_skill())
    eq(0.5, player:search_skill())
    eq(0.5, player:sneak_skill())
    eq(0.5, player:fuse_skill())
    eq(0.1, player:eat_skill())
    eq(0.01, player.combat:deflect_skill())
    eq(
      "health:10 turns:0 view distance:10 dodge:0.5 weapon:0.5 search:0.5 sneak:0.5 fuse:0.5 eat:0.1 deflect:0.01",
      player:get_attributes()
    )
  end)
end)
