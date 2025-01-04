local match = require("luassert.match")
local generated_defs = require("neohack.generated_defs")
local helper = require("tests.helpers")
local utils = require("neohack.utils")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

describe("attributes", function()
  helper.setup_game()
  it("example_entity", function()
    local attrs = generated_defs.example_entity():attributes()
    eq(23, #utils.keys(attrs))
    eq("number", type(attrs.damage))
  end)

  it("numeric_attributes", function()
    local attrs = generated_defs.numeric_attributes()
    eq(17, #utils.keys(attrs))
  end)
end)

describe("random_word_starting_with", function()
  helper.setup_game()

  it("a word", function()
    eq("abc", generated_defs.random_word_starting_with(generated_defs.enemy_list, "a"))

    eq("abc", generated_defs.random_word_starting_with(generated_defs.item_list, "a"))
  end)
end)

describe("random_letter", function()
  helper.setup_game()

  math.randomseed(12345)

  it("a letter", function()
    eq("j", generated_defs.random_letter())
  end)
end)

describe("allocate_portions", function()
  helper.setup_game()

  math.randomseed(12345)

  it("portions", function()
    local portions = generated_defs.allocate_portions(10)
    not_nil(portions.health)
    not_nil(portions.damage)
    not_nil(portions.durability)
    not_nil(portions.hit_rate)
    not_nil(portions.randomness)
    not_nil(portions.vision)
  end)
end)
