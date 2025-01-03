local Health = require("neohack.components.health")
local helpers = require("tests.helpers")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

describe("health", function()
  helpers.setup_game()

  it("is_dead", function()
    local health = Health.new(helpers.entity("one"), 10)

    eq(false, health:is_dead())

    health.health = 0
    eq(true, health:is_dead())

    health.health = 10
    health.alive = false
    eq(true, health:is_dead())
  end)

  it("check_dead", function()
    local health = Health.new(helpers.entity("one"), 10)

    eq(false, health:check_dead())

    health.health = 0
    eq(true, health:check_dead())

    health.health = 10
    health.alive = false
    eq(true, health:check_dead())
  end)
end)
