local Inventory = require("neohack.components.inventory")
local message = require("neohack.message")
local defs = require("neohack.defs")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local generated_defs = require("neohack.generated_defs")
local attributes = require("neohack.attributes")
local helpers = require("tests.helpers")
local Player = require("neohack.player")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

message.notify_func = print

describe("can_pickup", function()
  local inventory = Inventory.new(helpers.new_entity())
  it("can", function()
    eq(true, inventory:can_pickup(defs.new_entity_from_char("!", 1, 1)))
    eq(true, inventory:can_pickup(defs.new_entity_from_char(" ", 1, 1)))
  end)

  it("cannot", function()
    eq(false, inventory:can_pickup(defs.new_entity_from_char("A", 1, 1)))
  end)
end)

describe("pickup", function()
  it("get_inventory_item_with_index", function()
    local inventory = Inventory.new(helpers.new_entity())
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    eq("1:long_sword\n", inventory:get_inventory_item_with_index())
  end)

  it("get_spell_items", function()
    local inventory = Inventory.new(helpers.new_entity())
    state.current_floor = 1
    generated_defs.init()

    local item = Entity.new(defs.tome, 1, 1)
    item.speak.spell = generated_defs.generate_spell()
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal({}, inventory:get_spell_items())
  end)

  it("retrieve_item_char", function()
    local inventory = Inventory.new(helpers.new_entity())
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal(item, inventory:retrieve_item_char("!"))
  end)

  it("retrieve_items", function()
    local inventory = Inventory.new(helpers.new_entity())
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal(item, inventory:retrieve_items({ "long_sword" })[1])
  end)
end)

describe("slots", function()
  it("get_weapon", function()
    local inventory = Inventory.new(helpers.new_entity())
    eq(nil, inventory:get_weapon())
  end)

  it("wear", function()
    local inventory = Inventory.new(helpers.new_entity())
    eq("body= feet= head= left_hand= right_hand= ", inventory:get_wearing())

    inventory:wear("0", "head")
    eq("body= feet= head= left_hand= right_hand= ", inventory:get_wearing())

    local one = defs.new_entity_from_char("!", 1, 1)
    eq("long_sword", one.name)
    inventory:pickup_item(one)
    inventory:wear("1", "right_hand")
    eq("body= feet= head= left_hand= right_hand=long_sword ", inventory:get_wearing())
    eq("long_sword", inventory:get_weapon().name)

    local two = defs.new_entity_from_char("$", 1, 1)
    eq("coin", two.name)
    inventory:pickup_item(two)
    inventory:wear("coin", "right_hand")
    eq("body= feet= head= left_hand= right_hand=coin ", inventory:get_wearing())

    inventory:wear("0", "right_hand")
    eq("body= feet= head= left_hand= right_hand= ", inventory:get_wearing())
  end)
end)

describe("attributes", function()
  it("defaults", function()
    local inventory = Inventory.new(helpers.new_entity())
    eq(0, inventory:wear_effect(state.slot_types.head, attributes.vision, 4))
  end)
end)

describe("extract_all", function()
  it("returns all", function()
    local inventory = Inventory.new(helpers.new_entity())

    local one = defs.new_entity_from_char("$", 1, 1)
    local two = defs.new_entity_from_char("!", 1, 1)
    local three = defs.new_entity_from_char("l", 1, 1)
    inventory:pickup(one)
    inventory:pickup(two)
    inventory:pickup(three)
    eq(3, #inventory.items)

    local extracted = inventory:extract_all()
    eq(3, #extracted)
    eq(0, #inventory.items)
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
    eq("body= feet= head= left_hand= right_hand=wooden_leg ", one.inventory:get_wearing())
    eq(1, #one.inventory.items)
    eq("l", one.inventory.slots[state.slot_types.right_hand].movement.char)

    player.inventory:pickup(one)
    eq(1, #player.inventory.items)

    player.inventory:pilfer("coin")

    eq(3, #player.inventory.items)
    eq("coin", player.inventory.items[1].name)
    eq("wooden_leg", player.inventory.items[2].name)
    eq("long_sword", player.inventory.items[3].name)
  end)
end)
