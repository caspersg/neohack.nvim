local assert = require("luassert")
local chat = require("neohack.chat")
local api = require("neohack.api")
api.notify = print

describe("parse_request", function()
  it("handles nil", function()
    ---@diagnostic disable-next-line: param-type-mismatch
    assert.are.same(nil, chat.parse_request(nil))
  end)

  it("handles empty", function()
    assert.are.same(nil, chat.parse_request(""))
  end)

  it("handles spaces", function()
    assert.are.same(nil, chat.parse_request("    "))
  end)

  it("handles one word", function()
    assert.are.same({ action = "a" }, chat.parse_request("a"))
    assert.are.same({ action = "a" }, chat.parse_request(" a  "))
    assert.are.same({ action = "a" }, chat.parse_request("a  "))
    assert.are.same({ action = "a" }, chat.parse_request("    a"))
    assert.are.same({ action = "action" }, chat.parse_request(" action  "))
  end)

  it("handles two words", function()
    assert.are.same({ action = "a", object = "o" }, chat.parse_request("a o"))
    assert.are.same({ action = "action", object = "object" }, chat.parse_request("action object"))
  end)

  it("handles three words", function()
    assert.are.same({ action = "a", object = "o", target = "t" }, chat.parse_request("a o t"))
    assert.are.same(
      { action = "action", object = "object", target = "target" },
      chat.parse_request("action object target")
    )
    assert.are.same(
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
