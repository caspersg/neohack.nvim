local helpers = require("tests.helpers")
local highlight = require("neohack.highlight")
local assert = require("luassert")
local Def = require("neohack.def")

---@diagnostic disable-next-line: undefined-field

describe("highlight", function()
  helpers.setup_game()

  describe("generate_rgb", function()
    it("generates 0,255", function()
      local entity = helpers.new_entity("one")

      entity.type = Def.DefType.item
      local rgb = highlight.generate_rgb(entity)
      assert.are.same({ red = 65, green = 255, blue = 78 }, rgb)

      entity.type = Def.DefType.terrain
      rgb = highlight.generate_rgb(entity)
      assert.are.same({ red = 115, green = 255, blue = 138 }, rgb)

      entity.type = Def.DefType.enemy
      rgb = highlight.generate_rgb(entity)
      assert.are.same({ red = 155, green = 255, blue = 78 }, rgb)

      entity.attributes.health = 0
      entity.attributes.durability = 0
      entity.attributes.durability = 0

      rgb = highlight.generate_rgb(entity)
      assert.are.same({ red = 155, green = 0, blue = 78 }, rgb)
    end)
  end)
end)
