--- the definitions of the game pieces and movements
---

local Def = require("neohack.def")

local M = {}

M.player = " "
M.enemy_corpse = "x"
M.not_visible = "."
M.floor_char = " "

M.hidden_highlight = "LineNr" -- gray fg
M.hurt_highlight = "CurSearch" -- red bg
M.hitting_highlight = "Search" -- green bg
M.missing_highlight = "Question" -- yellow fg
M.cursor_hit_highlight = { bg = "#8f1122" } -- dark red bg
M.cursor_dodge_highlight = { bg = "#8f5d11" } -- dark orange bg

M.item_highlight = "Directory" -- green fg
M.enemy_highlight = "ErrorMsg" -- red fg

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
