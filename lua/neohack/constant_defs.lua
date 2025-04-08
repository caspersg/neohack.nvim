--- the definitions of the game pieces and movements
---

local Def = require("neohack.def")

local M = {}

M.player = " "
M.enemy_corpse = "x"
M.not_visible = "."
M.floor_char = " "

M.corpse_suffix = "_corpse"

-- M.hidden_highlight = "LineNr" -- gray fg

M.missing_highlight = "NeoHack_missing" -- yellow bg
M.hitting_highlight = "NeoHack_hitting" -- red bg

M.cursor_hit_highlight = { bg = "#8f1122" } -- dark red bg
M.cursor_dodge_highlight = { bg = "#8f5d11" } -- dark orange bg

M.slap = Def.new({
  type = Def.DefType.item,
  name = "slap",
  char = "slap", -- TODO: is this needed?
  damage = 1,
  durability = 10,
  hit_rate = 0.5,
  block_vision = false,
  view_distance = 1,
})

M.letters_lower = "abcdefghijklmnopqrstuvwxyz"

M.letters = M.letters_lower .. "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

M.directions = {
  { key = "h", name = "left" },
  { key = "j", name = "down" },
  { key = "k", name = "up" },
  { key = "l", name = "right" },
}

return M
