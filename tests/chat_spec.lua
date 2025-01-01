local match = require("luassert.match")
local message = require("neohack.message")
local chat = require("neohack.chat")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal
local not_nil = match.is_not_nil

message.notify_func = print

describe("parse_request", function()
  it("handles nil", function()
    ---@diagnostic disable-next-line: param-type-mismatch
    match.equal(nil, chat.parse_request(nil))
  end)

  it("handles empty", function()
    match.equal(nil, chat.parse_request(""))
  end)

  it("handles spaces", function()
    match.equal(nil, chat.parse_request("    "))
  end)

  it("handles one word", function()
    match.equal({ action = "a" }, chat.parse_request("a"))
    match.equal({ action = "a" }, chat.parse_request(" a  "))
    match.equal({ action = "a" }, chat.parse_request("a  "))
    match.equal({ action = "a" }, chat.parse_request("    a"))
    match.equal({ action = "action" }, chat.parse_request(" action  "))
  end)

  it("handles two words", function()
    match.equal({ action = "a", object = "o" }, chat.parse_request("a o"))
    match.equal({ action = "action", object = "object" }, chat.parse_request("action object"))
  end)

  it("handles three words", function()
    match.equal({ action = "a", object = "o", target = "t" }, chat.parse_request("a o t"))
    match.equal({ action = "action", object = "object", target = "target" }, chat.parse_request("action object target"))
    match.equal(
      { action = "action", object = "object", target = "target" },
      chat.parse_request(" action  object   target    ")
    )
  end)
end)

describe("no_action", function()
  -- TODO: not great tests, should test a return value

  it("handles empty", function()
    ---@diagnostic disable-next-line: missing-fields
    chat.no_action({})
  end)

  it("handles one word", function()
    chat.no_action({ action = "a" })
  end)

  it("handles two words", function()
    chat.no_action({ action = "a", object = "o" })
  end)

  it("handles three words", function()
    chat.no_action({ action = "a", object = "o", target = "t" })
  end)
end)
