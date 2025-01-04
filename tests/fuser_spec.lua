local match = require("luassert.match")
local message = require("neohack.message")
local fuse = require("neohack.fuser")
local defs = require("neohack.defs")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print

describe("fuse", function()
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
    not_nil(result)
    if result then
      eq("F", result.movement.char)
      eq(3, result.attributes.damage)
    end
  end)

  it("high", function()
    local one = defs.new_entity_from_char("!", 1, 1)
    local two = defs.new_entity_from_char("l", 2, 2)
    local result = fuse.fuse_entities(one, two, 100, 0.001, 0.1)
    not_nil(result)
    if result then
      eq("F", result.movement.char)
      eq(5, result.attributes.damage)
    end
  end)
end)
