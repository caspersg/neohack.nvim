-- lsp action, mark describe as defined global
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local message = require("neohack.message")

local match = require("luassert.match")
local eq = assert.are.same
local not_nil = match.is_not_nil

local function newE(name)
  return Entity.new({ char = name, name = "entity " .. name }, 1, 1)
end

describe("get_entity_at_pos", function()
  state.current_bufnr = 1
  message.notify_func = print

  it("handles nil", function()
    buffer.buffers[1] = {
      cells = {
        { nil },
      },
    }

    local result = buffer.get_entity_at_pos(1, 1)
    eq(nil, result)
  end)

  it("returns the cell", function()
    state.current_bufnr = 1
    buffer.buffers[1] = {
      cells = {
        { newE("a"), newE("b"), newE("c") },
        { newE("d"), newE("e"), newE("f") },
        { newE("g"), newE("h"), newE("i") },
      },
    }

    local result = buffer.get_entity_at_pos(2, 2)
    not_nil(result)
    eq("entity e", result.name)
  end)
end)
