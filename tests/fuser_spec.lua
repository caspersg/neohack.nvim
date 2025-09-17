local fuse = require("neohack.fuser")
local defs = require("neohack.defs")
local helpers = require("tests.helpers")
local assert = require("luassert")
local eq = assert.is.equal

describe("fuse", function()
  helpers.setup_game()

  it("fails", function()
    local one = defs.new_entity_from_char("!", 1, 1)
    local two = defs.new_entity_from_char("l", 2, 2)
    local result = fuse.fuse_entities(one, two, -100, 0, 0)
    eq(nil, result)
  end)

  it("low", function()
    local one = defs.new_entity_from_char("!", 1, 1)
    local two = defs.new_entity_from_char("l", 2, 2)
    local result = fuse.fuse_entities(one, two, 0.01, 0, 0)
    assert.is_not.equal(nil, result)
    if result then
      eq("F", result.movement.char)
      eq(3, result.attributes.damage)
    end
  end)

  it("high", function()
    local one = defs.new_entity_from_char("!", 1, 1)
    local two = defs.new_entity_from_char("l", 2, 2)
    local result = fuse.fuse_entities(one, two, 100, 0.001, 0.1)
    assert.is_not.equal(nil, result)
    if result then
      eq("F", result.movement.char)
      eq(5, result.attributes.damage)
    end
  end)
end)
