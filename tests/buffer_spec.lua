-- lsp action, mark describe as defined global
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local Entity = require("neohack.entity")
local message = require("neohack.message")

local match = require("luassert.match")
---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

local function newE(name)
  ---@diagnostic disable-next-line: missing-fields
  return Entity.new({ char = name, name = "entity " .. name }, 1, 1)
end

local function set_buffer(cells)
  state.current_bufnr = 1
  ---@diagnostic disable-next-line: missing-fields
  buffer.buffers[1] = {
    cells = cells,
  }
end

describe("get_entity_at_pos", function()
  message.notify_func = print

  it("handles nil", function()
    set_buffer({
      cells = {
        { nil },
      },
    })

    local result = buffer.get_entity_at_pos(1, 1)
    eq(nil, result)
  end)

  it("returns the cell", function()
    set_buffer({
      { newE("a"), newE("b"), newE("c") },
      { newE("d"), newE("e"), newE("f") },
      { newE("g"), newE("h"), newE("i") },
    })

    local result = buffer.get_entity_at_pos(2, 2)
    not_nil(result)
    ---@diagnostic disable-next-line: need-check-nil
    eq("entity e", result.name)
  end)
end)
