local helpers = require("tests.helpers")
local Speak = require("neohack.components.speak")
local defs = require("neohack.defs")
local state = require("neohack.state")
local Def = require("neohack.def")

---@diagnostic disable-next-line: undefined-field
local eq = assert.is.equal

describe("speak", function()
  helpers.setup_game()
  state.scan_area = function()
    local enemies = {}
    local items = {}
    return enemies, items
  end

  it("say word", function()
    local one = Speak.new(helpers.entity("one"))
    one:say({ "hello" })
  end)

  it("say and heard", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.entity("one"))
    one:say({ "hello" })
  end)

  it("cast", function()
    state.scan_area = function()
      return {
        { type = Def.DefType.enemy, name = "enemy" },
      }, {}
    end
    local one = Speak.new(helpers.entity("one"))
    one:say({ "hello" })
  end)
end)
