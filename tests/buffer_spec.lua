-- lsp action, mark describe as defined global
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local helpers = require("tests.helpers")
local assert = require("luassert")
local eq = assert.is.equal

helpers.setup_game()

describe("get_entity_at_pos", function()
  it("handles nil", function()
    helpers.set_buffer({
      cells = {
        { nil },
      },
    })

    local result = buffer.get_entity_at_pos(1, 1, true)
    eq(nil, result)
  end)

  it("returns the cell", function()
    helpers.set_buffer({
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
    })

    local result = buffer.get_entity_at_pos(2, 2)
    assert.is_not.equal(nil, result)
    ---@diagnostic disable-next-line: need-check-nil
    eq("entity e", result.name)
  end)

  it("returns the player", function()
    helpers.set_buffer({
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
    })

    state.player.movement.row = 2
    state.player.movement.col = 2

    local result = buffer.get_entity_at_pos(2, 2)
    assert.is_not.equal(nil, result)
    ---@diagnostic disable-next-line: need-check-nil
    eq("player", result.name)

    local result2 = buffer.get_entity_at_pos(2, 2, true)
    eq("entity e", result2.name)
  end)
end)

describe("cells_to_render", function()
  it("gets the chars", function()
    helpers.set_buffer({
      { "a", "b", "c" },
      { "d", "e", "f" },
      { "g", "h", "i" },
    })

    local result = buffer.cells_to_render(buffer.buffers[1].cells)
    assert.are.same({
      "abc",
      "def",
      "ghi",
    }, result)
  end)
end)
