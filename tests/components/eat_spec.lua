local helpers = require("tests.helpers")
local Eat = require("neohack.components.eat")
local defs = require("neohack.defs")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("sneak", function()
  helpers.setup_game()

  describe("skills", function()
    it("eat_skill", function()
      local combat = Eat.new(helpers.new_entity("one"))
      eq(0.1, combat:eat_skill())
    end)
  end)

  describe("eat", function()
    it("affects health", function()
      local eater = Eat.new(helpers.new_entity("one"))
      local one = defs.new_entity_from_char("+", 1, 1)
      eq(2, one.attributes.health)
      eq(10, eater.parent.attributes.health)

      eater.parent.inventory:pickup(one)
      eq(false, eater:eat({ one.name }))

      eq(12, eater.parent.attributes.health)
      --TODO: test other affects of eating
    end)
  end)
end)
