local actions = require("neohack.actions")
local match = require("luassert.match")
local message = require("neohack.message")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

actions.leader_key = " "
actions.tick = function()
  print("tick called")
end
message.notify_func = print

describe("parse_action", function()
  it("handles nil", function()
    ---@diagnostic disable-next-line: param-type-mismatch
    local action, request = actions.parse_action(nil)
    eq(nil, action)
    eq(nil, request)
  end)

  it("handles empty", function()
    local action, request = actions.parse_action("")
    eq(nil, action)
    eq(nil, request)
  end)

  it("handles spaces", function()
    local action, request = actions.parse_action("   ")
    eq(nil, action)
    eq(nil, request)
  end)

  it("handles help", function()
    local action, request = actions.parse_action("help")
    eq(actions.actions.help, action)
    match.equal({ action = "help" }, request)
  end)

  it("handles help spaces", function()
    local action, request = actions.parse_action("  help  ")
    eq(actions.actions.help, action)
    match.equal({ action = "help" }, request)
  end)

  it("handles help synonyms", function()
    eq(actions.actions.help, actions.parse_action("h"))
    eq(actions.actions.help, actions.parse_action("?"))
    eq(actions.actions.help, actions.parse_action("-h"))
    eq(actions.actions.help, actions.parse_action("-help"))
    eq(actions.actions.help, actions.parse_action("--help"))
  end)
end)
