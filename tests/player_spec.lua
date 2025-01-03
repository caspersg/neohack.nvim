local Player = require("neohack.player")
local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local defs = require("neohack.defs")
local helpers = require("tests.helpers")
local constant_defs = require("neohack.constant_defs")
local attributes = require("neohack.attributes")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

helpers.setup_game()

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
    local player = Player.new()

    local one = defs.new_entity_from_char("$", 1, 1)
    local two = defs.new_entity_from_char("!", 1, 1)
    player.inventory:pickup(one)
    player.inventory:pickup(two)
    eq(2, #player.inventory.items)

    player.inventory:wear("coin", "right_hand")
    eq(1, #player.inventory.items)
    eq("coin", player.inventory.slots["r"].name)
    eq("body: feet: head: left_hand: right_hand:coin ", player.inventory:get_wearing())
    eq(false, player.health:check_dead())

    player.health.health = 0
    eq(true, player.health:check_dead())
    player:died(1, 1)

    local player_corpse = buffer.buffers[1].cells[1][1]
    eq(constant_defs.enemy_corpse, player_corpse.movement.char)
    eq(2, #player_corpse.inventory.items)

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
    eq(0, player.inventory:wear_effect(state.slot_types.head, attributes.vision, 4))
    eq(10, player.vision:view_distance())
    eq(0.5, player.combat:dodge_skill())
    eq(0.5, player.combat:weapon_skill())
    eq(0.5, player.vision:search_skill())
    eq(0.5, player.sneak:sneak_skill())
    eq(0.5, player.fuse:fuse_skill())
    eq(0.1, player.eat:eat_skill())
    eq(0.01, player.combat:deflect_skill())
    eq(
      "@:player health:10 durability:20 damage:1 hit_rate:0.5 randomness:0.01 vision:0.5 inscription:\n dodge:0.5 weapon:0.5 deflect:0.01 sneak:0.5 fuse:0.5 eat:0.1 view distance:10 search:0.5\nwearing: body: feet: head: left_hand: right_hand: \nitems:\n turns:0",
      player:get_attributes()
    )
  end)
end)

describe("pilfer", function()
  it("pilfer", function()
    local player = Player.new()

    local one = defs.new_entity_from_char("$", 1, 1)
    local two = defs.new_entity_from_char("!", 1, 1)
    local three = defs.new_entity_from_char("l", 1, 1)

    one.inventory:pickup(two)
    one.inventory:pickup(three)
    one.inventory:wear("1", "right_hand")
    eq("body: feet: head: left_hand: right_hand:wooden_leg ", one.inventory:get_wearing())
    eq(1, #one.inventory.items)
    eq("l", one.inventory.slots[state.slot_types.right_hand].movement.char)

    player.inventory:pickup(one)
    eq(1, #player.inventory.items)

    player:pilfer("coin")

    eq(3, #player.inventory.items)
    eq("coin", player.inventory.items[1].name)
    eq("wooden_leg", player.inventory.items[2].name)
    eq("long_sword", player.inventory.items[3].name)
  end)
end)
