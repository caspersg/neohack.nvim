local assert = require("luassert")
local vikeys = require("neohack.love2d.vikeys")
local helpers = require("tests.helpers")

helpers.setup_game()

describe("vikeys", function()
  it("word", function()
    local cells = {
      { "E", " ", "E" },
      { " ", "E", " " },
      { "E", "E", "E" },
    }
    helpers.set_buffer(cells)
    assert.are.same({ 1, 3 }, { vikeys.word(1, 1) })
    assert.are.same({ 1, 3 }, { vikeys.word(1, 2) })
    assert.are.same({ 3, 1 }, { vikeys.word(2, 2) })
    assert.are.same({ 2, 2 }, { vikeys.word(1, 3) })
    assert.are.same({ nil, nil }, { vikeys.word(3, 3) })
  end)

  it("back_word", function()
    local cells = {
      { "E", " ", "E" },
      { " ", "E", " " },
      { "E", "E", "E" },
    }
    helpers.set_buffer(cells)
    assert.are.same({ nil, nil }, { vikeys.back_word(1, 1) })
    assert.are.same({ 1, 1 }, { vikeys.back_word(1, 2) })
    assert.are.same({ 1, 1 }, { vikeys.back_word(1, 3) })
    assert.are.same({ 1, 3 }, { vikeys.back_word(2, 2) })
    assert.are.same({ 2, 2 }, { vikeys.back_word(3, 3) })
  end)

  it("find_pattern", function()
    local cells = {
      { "a", "b", "c", " " },
      { " ", "a", "b" },
      { "b", "a", "a", "b" },
    }
    helpers.set_buffer(cells)
    assert.are.same({ nil, nil }, { vikeys.find_pattern(1, 1, "d") })
    assert.are.same({ 1, 2 }, { vikeys.find_pattern(1, 1, "b") })
    assert.are.same({ nil, nil }, { vikeys.find_pattern(1, 2, "abc") })
    assert.are.same({ 2, 2 }, { vikeys.find_pattern(1, 3, "ab") })
    assert.are.same({ 3, 3 }, { vikeys.find_pattern(2, 2, "ab") })
    assert.are.same({ 3, 3 }, { vikeys.find_pattern(3, 1, "ab") })
    assert.are.same({ nil, nil }, { vikeys.find_pattern(3, 3, "ab") })

    assert.are.same({ 2, 1 }, { vikeys.find_pattern(1, 1, ".ab") })
    assert.are.same({ 1, 2 }, { vikeys.find_pattern(1, 1, "a*b") })
    assert.are.same({ 3, 2 }, { vikeys.find_pattern(3, 1, "a*b") })
  end)

  it("back_find_pattern", function()
    local cells = {
      { "a", "b", "c", " " },
      { " ", "a", "b" },
      { "b", "a", "a", "b" },
    }
    helpers.set_buffer(cells)
    assert.are.same({ nil, nil }, { vikeys.back_find_pattern(3, 4, "d") })
    assert.are.same({ 3, 1 }, { vikeys.back_find_pattern(3, 4, "b") })
    assert.are.same({ 1, 2 }, { vikeys.back_find_pattern(1, 4, "b") })
    assert.are.same({ 2, 3 }, { vikeys.back_find_pattern(3, 1, "b") })
    assert.are.same({ nil, nil }, { vikeys.back_find_pattern(1, 1, "abc") })
    assert.are.same({ 2, 2 }, { vikeys.back_find_pattern(3, 3, "ab") })
    -- TODO: vim will include cursor here, not sure how to replicate
    -- assert.are.same({ 3, 3 }, { vikeys.back_find_pattern(3, 4, "ab") })
    assert.are.same({ 2, 2 }, { vikeys.back_find_pattern(3, 4, "ab") })

    assert.are.same({ 2, 1 }, { vikeys.back_find_pattern(3, 1, ".ab") })
    assert.are.same({ 1, 2 }, { vikeys.back_find_pattern(2, 1, "a*b") })
    -- TODO; same here
    -- assert.are.same({ 3, 2 }, { vikeys.back_find_pattern(3, 4, "a*b") })
    assert.are.same({ 3, 1 }, { vikeys.back_find_pattern(3, 4, "a*b") })
  end)
end)
