local Player = require("neohack.player")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local defs = require("neohack.defs")
local helpers = require("tests.helpers")
local constant_defs = require("neohack.constant_defs")
local attributes = require("neohack.attribute_getters")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

helpers.setup_game()

describe("health", function()
  local player = Player.new()
  it("is_dead", function()
    eq(false, player.health:is_dead())

    player.attributes.health = 0
    eq(true, player.health:is_dead())

    player.attributes.health = 10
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
    eq("body= feet= head= left_hand= right_hand=coin ", player.inventory:get_wearing())
    eq(false, player.health:check_dead())

    player.attributes.health = 0
    eq(true, player.health:check_dead())
    player:died(1, 1)

    local player_corpse = buffer.buffers[1].cells[1][1]
    eq(constant_defs.enemy_corpse, player_corpse.movement.char)
    eq(2, #player_corpse.inventory.items)

    player.attributes.health = 10
    player.health.alive = false
    eq(true, player.health:check_dead())
  end)
end)

describe("inventory", function()
  local player = Player.new()
  it("get_inventory", function()
    eq("wearing: body= feet= head= left_hand= right_hand= \nitems:\n", player.inventory:get_inventory())
  end)

  it("get_weapon", function()
    eq(nil, player.inventory:get_weapon())
  end)
end)

describe("inspect", function()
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
      "name=player char=@ row=0 col=0 health=10 durability=20 damage=1 weapon_damage=1 hit_rate=0.5 dodge_skill=0.5 weapon_skill=0.5 deflect_skill=0.01 sneak_skill=0.5 fuse_skill=0.5 eat_skill=0.1 view_distance=10 search_skill=0.5 vision=0.5 inscription= randomness=0.01 wearing: body= feet= head= left_hand= right_hand= \nitems:\n   turns:0",
      player:inspect()
    )
  end)
end)
