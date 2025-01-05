local helpers = require("tests.helpers")
local Fuse = require("neohack.components.fuse")
local defs = require("neohack.defs")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("fuse", function()
  helpers.setup_game()

  describe("skills", function()
    it("fuse_skill", function()
      local combat = Fuse.new(helpers.new_entity("one"))
      eq(0.5, combat:fuse_skill())
    end)
  end)

  describe("try", function()
    it("try_fuse success", function()
      local fuser = Fuse.new(helpers.new_entity("one"))
      local one = defs.new_entity_from_char("!", 1, 1)
      local two = defs.new_entity_from_char("l", 1, 1)

      fuser.parent.inventory:pickup(one)
      fuser.parent.inventory:pickup(two)
      eq(2, #fuser.parent.inventory.items)

      fuser:fuse({ one.name, two.name })
      eq(1, #fuser.parent.inventory.items)
    end)
  end)
end)
