local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print
state.current_bufnr = 1
---@diagnostic disable-next-line: missing-fields
buffer.buffers[1] = {
  cells = { {}, {} },
}

describe("health", function()
  it("is_dead", function()
    local health = Health.new(10)

    eq(false, health:is_dead())

    health.health = 0
    eq(true, health:is_dead())

    health.health = 10
    health.alive = false
    eq(true, health:is_dead())
  end)

  it("check_dead", function()
    local health = Health.new(10)

    eq(false, health:check_dead())

    health.health = 0
    eq(true, health:check_dead())

    health.health = 10
    health.alive = false
    eq(true, health:check_dead())
  end)
end)
