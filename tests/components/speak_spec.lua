local helpers = require("tests.helpers")
local Speak = require("neohack.components.speak")
local state = require("neohack.state")
local Def = require("neohack.def")
local Spell = require("neohack.spells")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("speak", function()
  helpers.setup_game()
  state.scan_area = function()
    local enemies = {}
    local items = {}
    return enemies, items
  end

  it("say word", function()
    local one = Speak.new(helpers.new_entity("one"))
    one:say("hello", "")
  end)

  it("say and heard", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.new_entity("one"))
    one:say("hello", "enemy")
  end)

  it("cast", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.new_entity("one"))
    local spell = helpers.new_entity("spell")
    spell.speak.spell = {
      inscription = "spell",
      effect = Spell.effects.friendship,
    }
    one.parent.inventory:pickup(spell)

    one:say("spell", "enemy")
  end)

  it("spells_spoken", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.new_entity("one"))
    local spell = helpers.new_entity("spell")
    spell.speak.spell = {
      inscription = "magic_word",
      effect = Spell.effects.friendship,
    }
    spell.type = Def.DefType.item
    one.parent.inventory:pickup(spell)
    eq("1:spell\n", one.parent.inventory:get_inventory_item_with_index())

    local casting, effects = one:spells_spoken("magic_word")
    eq(1, #casting)
    eq("friendship ", effects)
  end)

  it("entities_that_heard", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.new_entity("one"))

    local entities = one:entities_that_heard("enemy")
    eq(1, #entities)
    eq("enemy", entities[1].name)
  end)
end)
