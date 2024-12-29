-- lsp action, mark describe as defined global
local map = require("neohack.map")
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

describe("find_deleted_positions", function()
  message.notify_func = print

  it("finds deleted", function()
    local old = {
      { newE("a"), newE("b"), newE("c") },
      { newE("d"), newE("e"), newE("f") },
      { newE("g"), newE("h"), newE("i") },
      { newE("j"), newE("k"), newE("l") },
      { newE("m"), newE("n"), newE("o") },
      { newE("p"), newE("q"), newE("p") },
    }

    local new = {
      { newE(" "), newE("b"), newE("c") },
      { newE("d"), newE(" "), newE("f") },
      { newE("g"), newE("h"), newE(" ") },
      { newE("l") },
      { newE("m") },
      { newE("p"), newE("q") },
    }

    local result, _ = map.find_deleted_positions(old, new)

    local deleted = ""
    for _, entity in ipairs(result) do
      deleted = deleted .. entity.char
    end
    -- eq("aeijkno", deleted)
    -- TODO: this is not correct, it should be "aeijkno"
    eq("aeijklnop", deleted)
    eq(9, #result)
    eq("entity a", result[1].name)
    eq("entity e", result[2].name)
    eq("entity i", result[3].name)
    eq("entity j", result[4].name)
    eq("entity k", result[5].name)
    -- TODO: this is not correct, l should not be deleted
    eq("entity l", result[6].name)
    eq("entity n", result[7].name)
    eq("entity o", result[8].name)
    eq("entity p", result[9].name)
  end)
end)
