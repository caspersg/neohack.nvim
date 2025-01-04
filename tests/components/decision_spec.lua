local helpers = require("tests.helpers")
local Decision = require("neohack.components.decision")
local Def = require("neohack.def")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("decision", function()
  helpers.setup_game()

  it("randomness", function()
    local one = Decision.new(helpers.new_entity("one"), 0.5)
    eq(0.5, one.parent.attributes.randomness)
  end)

  it("choose_target", function()
    local one = Decision.new(helpers.new_entity("enemy"), 0.5)

    local enemy = helpers.new_entity("one")
    enemy.type = Def.DefType.enemy
    local player = helpers.new_entity("player")
    player.type = Def.DefType.player
    local friend = helpers.new_entity("friend")
    friend.type = Def.DefType.friend
    local item = helpers.new_entity("item")
    item.type = Def.DefType.item

    one:choose_target({ one.parent, enemy })
    eq(nil, one.parent.attributes.target)

    one:choose_target({ one.parent, enemy, item })
    eq("item", one.parent.attributes.target.type)

    one.parent.attributes.target = nil
    one:choose_target({ one.parent, enemy, item, friend })
    eq("friend", one.parent.attributes.target.type)

    -- keep old target
    one:choose_target({ one.parent, enemy, item, friend, player })
    eq("friend", one.parent.attributes.target.type)

    one.parent.attributes.target = nil
    one:choose_target({ one.parent, enemy, item, friend, player })
    eq("player", one.parent.attributes.target.type)
  end)
end)
