local helpers = require("tests.helpers")
local Movement = require("neohack.components.movement")
local moves = require("neohack.moves")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("movement", function()
  helpers.setup_game()

  describe("attributes", function()
    it("has defaults", function()
      local one = Movement.new(helpers.new_entity("one"), "o", moves.four, 1, 2, false)
      eq("o", one.char)
      eq(moves.four, one.moves)
      eq(1, one.row)
      eq(2, one.col)
      eq(true, one.visible)
      eq(0.01, one.parent.attributes.scared)
      eq(false, one.seen)
      eq(false, one.parent.attributes.block_vision)
    end)
  end)
end)
