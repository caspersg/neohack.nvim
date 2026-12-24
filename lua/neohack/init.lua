--- neohack.nvim
--- neovim main entry point
--- equivalent to lua/main.lua for love2d

local M = {}

local game = require("neohack.game")
local vim_message = require("neohack.vim.vim_message")
local actions = require("neohack.actions")
local highlight = require("neohack.highlight")
local render = require("neohack.vim.render")
local vim_cursor = require("neohack.vim.cursor")
local vim_render = require("neohack.vim.render")
local vim_keymaps = require("neohack.vim.keymaps")
local vim_async = require("neohack.vim.async")
local vim_edits = require("neohack.vim.edits")
local vim_io = require("neohack.vim.io")
local api = require("neohack.api")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local map = require("neohack.map")

---comment
M.start_game = function()
  game.start_game()

  -- hide initial buffer state
  map.show_visible_line_of_sight(state.current_level, state.player.vision:view_distance())
  buffer.write_buf()

  if state.realtime then
    vim_async.loop(function()
      local this_turn_ms = api.async.get_time()
      local update = game.realtime_tick(this_turn_ms)

      --- TODO: try this
      if update or state.update then
        buffer.write_buf()
        buffer.animations()
        state.update = false
      end
    end, state.tick_ms)
  end
end

---comment
M.end_game = function()
  game.end_game()
  vim_async.loop_stop()
end

--- setup the plugin
--- @param opts table: configuration options
M.setup = function(opts)
  -- TODO: get custom highlights working
  -- vim.cmd("hi NeoHackHit ctermbg=Red guibg=Red")
  -- vim.api.nvim_set_hl(vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", { fg = "Red", bg = "Black" })

  --- TODO: separate map generate seed from the rest
  math.randomseed(12345)

  -- state.animations_enabled = false

  -- local leader could be an idea
  actions.leader_key = "<space>"

  api.notify = vim_message.send_to_message_buf
  api.debug = vim_message.send_to_message_buf
  api.cursor = vim_cursor
  api.render = vim_render
  api.keymaps = vim_keymaps
  api.async = vim_async
  api.edits = vim_edits
  api.io = vim_io

  state.debug = false
  state.trace = false

  state.rows = 30
  state.cols = 160
  game.generations = 10000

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
