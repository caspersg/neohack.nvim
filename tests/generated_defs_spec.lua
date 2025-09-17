local assert = require("luassert")
local generated_defs = require("neohack.generated_defs")
local helpers = require("tests.helpers")
local utils = require("neohack.utils")

local eq = assert.is.equal

describe("attributes", function()
  helpers.setup_game()
  it("example_entity", function()
    local attrs = generated_defs.example_entity():get_attributes()
    eq(21, #utils.keys(attrs))
    eq("number", type(attrs.damage))
  end)

  it("numeric_attributes", function()
    local attrs = generated_defs.numeric_attributes()
    eq(16, #utils.keys(attrs))
  end)
end)

describe("random_word_starting_with", function()
  helpers.setup_game()

  it("a word", function()
    eq("abc", generated_defs.random_word_starting_with(generated_defs.enemy_list, "a"))

    eq("abc", generated_defs.random_word_starting_with(generated_defs.item_list, "a"))
  end)
end)

describe("random_letter", function()
  helpers.setup_game()

  math.randomseed(12345)

  it("a letter", function()
    eq("j", generated_defs.random_letter())
  end)
end)

describe("allocate_portions", function()
  helpers.setup_game()

  math.randomseed(12345)

  it("portions", function()
    local portions = generated_defs.allocate_portions(10)
    assert.is_not.equal(nil, portions.health)
    assert.is_not.equal(nil, portions.damage)
    assert.is_not.equal(nil, portions.durability)
    assert.is_not.equal(nil, portions.hit_rate)
    assert.is_not.equal(nil, portions.randomness)
    assert.is_not.equal(nil, portions.vision)
    assert.is_not.equal(nil, portions.speed)
  end)
end)

describe("generate_effect", function()
  math.randomseed(12345)
  helpers.setup_game()

  it("cast effect attribute", function()
    ---@type Effect
    local effect = generated_defs.generate_effect()
    assert.is_not.equal(nil, effect.name)

    local entity = helpers.new_entity("one")
    local attrs = entity:get_attributes()
    assert.are.same(attrs, entity:get_attributes())
    effect.cast(entity, 1)
    -- some attribute was affected by the spell
    assert.are_not.same(attrs, entity:get_attributes())
  end)
end)

describe("generate_speed", function()
  math.randomseed(12345)
  helpers.setup_game()

  it("speed attribute", function()
    local attrs = generated_defs.example_entity():get_attributes()
    eq("number", type(attrs.speed))
    assert.is_not.equal(0, attrs.speed)
  end)
end)
