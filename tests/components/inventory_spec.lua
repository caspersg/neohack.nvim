local Inventory = require("neohack.components.inventory")
local message = require("neohack.message")
local defs = require("neohack.defs")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local generated_defs = require("neohack.generated_defs")
local attributes = require("neohack.attributes")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print

describe("can_pickup", function()
  local inventory = Inventory.new()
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
    local inventory = Inventory.new()
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    eq("1:long_sword\n", inventory:get_inventory_item_with_index())
  end)

  it("get_spell_items", function()
    local inventory = Inventory.new()
    state.current_floor = 1
    generated_defs.init()

    local item = Entity.new(defs.tome, 1, 1)
    item.inscription = generated_defs.generate_spell()
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal({}, inventory:get_spell_items())
  end)

  it("retrieve_item_char", function()
    local inventory = Inventory.new()
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal(item, inventory:retrieve_item_char("!"))
  end)

  it("retrieve_items", function()
    local inventory = Inventory.new()
    local item = defs.new_entity_from_char("!", 1, 1)
    inventory:pickup(item)
    eq(item, inventory:get_items()[1])
    match.equal(item, inventory:retrieve_items({ "long_sword" })[1])
  end)
end)

describe("slots", function()
  it("get_weapon", function()
    local inventory = Inventory.new()
    eq(nil, inventory:get_weapon())
  end)

  it("wear", function()
    local inventory = Inventory.new()
    eq("body: feet: head: left_hand: right_hand: ", inventory:get_wearing())

    inventory:wear("0", "head")
    eq("body: feet: head: left_hand: right_hand: ", inventory:get_wearing())

    local one = defs.new_entity_from_char("!", 1, 1)
    eq("long_sword", one.name)
    inventory:pickup_item(one)
    inventory:wear("1", "right_hand")
    eq("body: feet: head: left_hand: right_hand:long_sword ", inventory:get_wearing())
    eq("long_sword", inventory:get_weapon().name)

    local two = defs.new_entity_from_char("$", 1, 1)
    eq("coin", two.name)
    inventory:pickup_item(two)
    inventory:wear("coin", "right_hand")
    eq("body: feet: head: left_hand: right_hand:coin ", inventory:get_wearing())

    inventory:wear("0", "right_hand")
    eq("body: feet: head: left_hand: right_hand: ", inventory:get_wearing())
  end)
end)

describe("attributes", function()
  it("defaults", function()
    local inventory = Inventory.new()
    eq(0, inventory:wear_effect(state.slot_types.head, attributes.vision, 4))
  end)
end)

describe("extract_all", function()
  it("returns all", function()
    local inventory = Inventory.new()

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
