--- neohack.nvim
---

local M = {}

local game = require("neohack.game")
local message = require("neohack.message")
local vim_message = require("neohack.vim.vim_message")
local actions = require("neohack.actions")
local highlight = require("neohack.highlight")
local render = require("neohack.vim.render")
local vim_cursor = require("neohack.vim.cursor")
local api = require("neohack.api")

---comment
M.start_game = function()
  game.start_game()
end

---comment
M.end_game = function()
  game.end_game()
end

--- setup the plugin
--- @param opts table: configuration options
M.setup = function(opts)
  -- TODO: get custom highlights working
  -- vim.cmd("hi NeoHackHit ctermbg=Red guibg=Red")
  -- vim.api.nvim_set_hl(vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", { fg = "Red", bg = "Black" })

  --- TODO: separate map generate seed from the rest
  math.randomseed(12345)

  -- state.debug = true
  -- state.animations_enabled = false

  -- local leader could be an idea
  actions.leader_key = "<space>"
  -- message.notify_func = print
  message.notify_func = vim_message.send_to_message_buf
  -- message.notify_func = function(s)
  --   vim.notify(s, vim.log.levels.INFO)
  -- end
  api.cursor = vim_cursor

  vim.api.nvim_create_user_command(
    "StartGame",
    M.start_game,
    { nargs = 0, desc = "Start a NeoHack game with existing buffer" }
  )

  vim.api.nvim_create_user_command("EndGame", M.end_game, { nargs = 0, desc = "End the current NeoHack game" })

  highlight.setup_highlights()
  game.open_ui = render.open_ui
end

M.status_line = function()
  return game.status_line()
end

return M
