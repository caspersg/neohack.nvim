local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")
local Inventory = require("neohack.components.inventory")
local Combat = require("neohack.components.combat")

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

describe("combat", function()
  it("dodge", function()
    local inventory = Inventory.new()
    local health = Health.new(inventory, 10)
    local combat = Combat.new(inventory, health)

    local attacker = { name = "attacker" }
    combat:dodge(attacker)
  end)

  it("dodge_skill", function()
    local inventory = Inventory.new()
    local health = Health.new(inventory, 10)
    local combat = Combat.new(inventory, health)

    eq(0.5, combat:dodge_skill())
  end)
end)
