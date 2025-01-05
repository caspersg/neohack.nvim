local helpers = require("tests.helpers")
local Sneak = require("neohack.components.sneak")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("sneak", function()
  helpers.setup_game()

  describe("skills", function()
    it("sneak_skill", function()
      local combat = Sneak.new(helpers.new_entity("one"))
      eq(0.5, combat:sneak_skill())
    end)
  end)

  describe("try", function()
    it("try_sneak success", function()
      local one = Sneak.new(helpers.new_entity("one"))
      local two = Sneak.new(helpers.new_entity("one"))
      two.parent.attributes.vision = 0.01
      eq(true, one:try_sneak(two))
    end)

    it("try_sneak failure", function()
      local one = Sneak.new(helpers.new_entity("one"))
      local two = Sneak.new(helpers.new_entity("one"))
      two.parent.attributes.vision = 1
      eq(false, one:try_sneak(two))
    end)
  end)
end)
