local Inventory = require("neohack.components.inventory")
local message = require("neohack.message")
local defs = require("neohack.defs")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local generated_defs = require("neohack.generated_defs")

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

describe("pickup_player_corpse", function()
  it("get_inventory_item_with_index", function()
    local inventory = Inventory.new()
    local item = defs.new_entity_from_char("!", 1, 1)
    state.corpse.items = { item }
    inventory:pickup_player_corpse()
    eq(item, inventory:get_items()[1])
    eq("1:long_sword\n", inventory:get_inventory_item_with_index())
  end)
end)
