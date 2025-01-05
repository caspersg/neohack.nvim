local Health = require("neohack.components.health")
local helpers = require("tests.helpers")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("health", function()
  helpers.setup_game()

  it("is_dead", function()
    local health = Health.new(helpers.new_entity("one"), 10)

    eq(false, health:is_dead())

    health.parent.attributes.health = 0
    eq(true, health:is_dead())

    health.parent.attributes.health = 10
    health.alive = false
    eq(true, health:is_dead())
  end)

  it("check_dead", function()
    local health = Health.new(helpers.new_entity("one"), 10)

    eq(false, health:check_dead())

    health.parent.attributes.health = 0
    eq(true, health:check_dead())

    health.parent.attributes.health = 10
    health.alive = false
    eq(true, health:check_dead())
  end)
end)
