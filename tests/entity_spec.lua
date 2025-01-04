local helper = require("tests.helpers")
local Entity = require("neohack.entity")
local utils = require("neohack.utils")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

local function new_entity()
  local def = {
    name = "one",
    type = "enemy",
    char = "o",
    moves = nil,
    block_vision = false,
    health = 10,
    damage = 1,
    durability = 10,
    hit_rate = 0.5,
    vision = 0.5,
    randomness = 0.1,
  }
  return Entity.new(def, 1, 1)
end

describe("entity", function()
  helper.setup_game()

  it("inspect", function()
    eq(
      "name=one char=o row=1 col=1 health=10 durability=10 damage=1 hit_rate=0.5 dodge_skill=0.5 weapon_skill=0.5 deflect_skill=0.01 sneak_skill=0.5 fuse_skill=0.5 eat_skill=0.1 view_distance=10 search_skill=0.5 vision=0.5 inscription= randomness=0.1 wearing: body= feet= head= left_hand= right_hand= \nitems:\n ",
      new_entity():inspect()
    )
  end)

  it("returns all number attributes", function()
    local attrs = new_entity():attributes()
    eq("number", type(attrs["health"]))
    eq(10, attrs["health"])
    eq(22, #utils.keys(attrs))
  end)
end)
