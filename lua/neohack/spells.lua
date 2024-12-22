local Def = require("neohack.def")
local M = {}

---@class Effect
---@field name string name of the effect
---@field cast function(target: Def, amount: number)

---@class Spell
---@field inscription string the words to cast the spell
---@field effect Effect the effect of the spell

---@type table<string, table>
M.effects = {

  fear = {
    name = "fear",
    cast = function(target, amount)
      target.scared = 0.2 * amount
    end,
  },

  damage = {
    name = "damage",
    cast = function(target, amount)
      target.health = target.health - (1 * amount)
      -- TODO: test for death
    end,
  },

  blind = {
    name = "blind",
    cast = function(target, amount)
      target.vision = target.vision - (0.5 * amount)
    end,
  },

  invisible = {
    name = "invisible",
    cast = function(target, amount)
      target.block_vision = false
      -- TODO: test for death
    end,
  },

  wizard_eyes = {
    name = "wizard eyes",
    cast = function(target, amount)
      target.type = Def.DefType.friend
      target.block_vision = false
    end,
  },
}

return M
