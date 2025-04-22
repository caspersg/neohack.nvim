local buffer = require("neohack.buffer")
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

-- these numbers just happen to fit with 1080p fullscreen and scale 1

function love.draw()
  love_render.f:draw()
  -- love_render.write_messages()
  love_cursor.write_cursor()
  love_render.write_status_line(game.status_line())
end

local function init()
  love.window.setFullscreen(true)
  local resX, resY = love.graphics.getDimensions()

  local scale = 1
  local charWidth = 9 * scale --* self.scale default 1
  local charHeight = 16 * scale --* self.scale default 1
  local messageX = 10
  local rows = math.floor((resY / charHeight) - messageX - 1) --56
  local cols = math.floor(resX / charWidth) --213
  local generations = cols * 100

  -- equivalent to lua/neohack/init.lua
  love_render.init(rows, cols, messageX, scale)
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
  state.debug = false
  state.trace = false

  love_cursor.init()
end

local function start_game()
  -- equivalent to lua/neohack/game.lua:22
  game.start_game()
  game.turn_logic()
end

function love.load()
  init()
  start_game()
end

local update = true

function love.update()
  if not state.running then
    return
  end

  if update then
    buffer.write_buf()
    buffer.animations()
    update = false
  end
  love_async.on_update()
end

--- for special characters only
function love.keypressed(key)
  if not state.running then
    return
  end

  love_keymaps.keypressed(key)
  -- state change only, no game tick
end

function love.textinput(key)
  if not state.running then
    return
  end

  if love_keymaps.textinput(key) then
    game.turn_logic()
    update = true
  end
end
