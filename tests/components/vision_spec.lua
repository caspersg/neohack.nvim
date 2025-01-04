local helpers = require("tests.helpers")
local Vision = require("neohack.components.vision")
local defs = require("neohack.defs")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("vision", function()
  helpers.setup_game()

  describe("skills", function()
    it("search_skill", function()
      local one = Vision.new(helpers.new_entity("one"), 1, 10)
      eq(0.5, one:search_skill())
    end)
  end)

  describe("view_distance", function()
    it("try_sneak success", function()
      local one = Vision.new(helpers.new_entity("one"), 1, 10)
      eq(10, one:view_distance())

      local two = defs.new_entity_from_char("!", 1, 1)
      two.attributes.vision = 3
      one.parent.inventory:pickup(two)
      one.parent.inventory:wear(two.name, "h")
      eq(22, one:view_distance())
    end)
  end)
end)
