--- the definitions of the game pieces and movements
---

local Def = require("neohack.def")

local M = {}

M.player = "@"
M.enemy_corpse = "x"
M.player_corpse = "X"
M.not_visible = "."

M.slap = Def.new({
  type = Def.DefType.item,
  name = "slap",
  char = "slap", -- TODO: is this needed?
  damage = 1,
  durability = 10,
  hit_rate = 0.5,
  block_vision = false,
})

return M
