local Player = require("neohack.player")
local message = require("neohack.message")
local defs = require("neohack.defs")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local generated_defs = require("neohack.generated_defs")
local buffer = require("neohack.buffer")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print
state.current_bufnr = 1
---@diagnostic disable-next-line: missing-fields
buffer.buffers[1] = {
  cells = {},
}

describe("health", function()
  local player = Player.new()
  it("is_dead", function()
    eq(false, player:is_dead())

    player.health = 0
    eq(true, player:is_dead())

    player.health = 10
    player.alive = false
    eq(true, player:is_dead())
  end)
end)

describe("inventory", function()
  local player = Player.new()
  it("get_inventory", function()
    eq("wearing: body: feet: head: left_hand: right_hand: \nitems:\n\nkills: ", player:get_inventory())
  end)

  it("get_weapon", function()
    eq("slap", player:get_weapon().name)
  end)

  it("wear", function()
    eq("body: feet: head: left_hand: right_hand: ", player:get_wearing())
    player:wear("0", "head")
    eq("body: feet: head: left_hand: right_hand: ", player:get_wearing())
  end)
end)

describe("attributes", function()
  local player = Player.new()
  it("defaults", function()
    eq(0, player:wear_effect(state.slots.head, "vision", 4))
    eq(10, player:view_distance())
    eq(0.5, player:dodge_skill())
    eq(0.5, player:weapon_skill())
    eq(0.5, player:search_skill())
    eq(0.5, player:sneak_skill())
    eq(0.5, player:fuse_skill())
    eq(0.1, player:eat_skill())
    eq(0.01, player:deflect_skill())
    eq(
      "health:10 turns:0 view distance:10 dodge:0.5 weapon:0.5 search:0.5 sneak:0.5 fuse:0.5 eat:0.1 deflect:0.01",
      player:get_attributes()
    )
  end)
end)
