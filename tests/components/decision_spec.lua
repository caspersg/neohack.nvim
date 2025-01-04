local helpers = require("tests.helpers")
local Decision = require("neohack.components.decision")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("decision", function()
  helpers.setup_game()

  it("randomness", function()
    local one = Decision.new(helpers.entity("one"), 0.5)
    eq(0.5, one.randomness)
  end)
end)
