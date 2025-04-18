-- local utils = require("neohack.utils")

-- fake a global vim for now
vim = {
  api = {
    nvim_create_namespace = function() end,
    nvim_create_augroup = function() end,
    nvim_command = function() end,
  },
}

local state = require("neohack.state")
local love_render = require("neohack.love2d.render")
local game = require("neohack.game")
local actions = require("neohack.actions")
local api = require("neohack.api")
local love_cursor = require("neohack.love2d.cursor")
local love_keymaps = require("neohack.love2d.keymaps")
local love_async = require("neohack.love2d.async")

---@type Rogue
local rog = nil

local rows = 50
local cols = 100
local generations = 10000
local messageX = 10

function love.draw()
  love_render.f:draw()
  -- love_render.write_messages()
  love_cursor.write_cursor()
end

local function init()
  -- equivalent to lua/neohack/init.lua
  love_render.init(rows, cols, messageX)
  -- TODO: setup love2d equivalent
  game.open_ui = function() end

  api.notify = love_render.notify
  api.debug = love_render.debug
  api.cursor = love_cursor
  api.render = love_render
  api.keymaps = love_keymaps
  api.async = love_async

  state.rows = rows
  state.cols = cols
  game.generations = generations

  actions.leader_key = "<space>"
  state.debug = true
  state.trace = false

  love_cursor.init()
end

local function start_game()
  -- equivalent to lua/neohack/game.lua:22
  game.start_game()
end

function love.load()
  init()
  start_game()
end

local update = false

function love.update()
  if update then
    game.handle_moved()

    update = false
  end
  love_async.on_update()
end

function love.keypressed(key)
  love_keymaps.keypressed(key)
end

function love.textinput(key)
  if love_keymaps.textinput(key) then
    update = true
  end
end
