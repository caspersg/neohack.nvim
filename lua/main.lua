--- love2d main entry point
--- equivalent to lua/neohack/init.lua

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
local love_edits = require("neohack.love2d.edits")
local love_io = require("neohack.love2d.io")
local message = require("neohack.message")

---@type Rogue
local rog = nil

local profile = false

local paused = false

-- these numbers just happen to fit with 1080p fullscreen and scale 1

local count = 0
function love.draw()
  love_render.f:draw()
  love_render.write_messages()
  love_render.write_menu()
  love_cursor.write_cursor()
  love_render.write_status_line(game.status_line())
  love_render.draw_ui()

  if profile then
    count = count + 1
    if count % 10 == 0 then
      -- love.graphics.setColor(0, 1, 1, 1)
      api.debug(love.report or "Please wait...")
    end
  end
end

local function init()
  local rows, cols, messageX, scale = love_render.derive_grid()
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
  api.edits = love_edits
  api.io = love_io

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
  love_keymaps.notify_keys() -- show basic movement keys
  game.turn_logic()
  state.update = true
end

function love.load()
  init()
  start_game()

  if profile then
    love.profiler = require("profile")
    love.profiler.start()
  end
end

local last_tick_s = 0
function love.update(dt)
  if not state.running then
    return
  end

  local update = false
  if not paused then
    last_tick_s = last_tick_s + dt
    if state.realtime and last_tick_s > (state.tick_ms / 1000) then
      -- api.debug("tick", last_tick_s)
      last_tick_s = 0
      local this_turn_ms = api.async.get_time()
      update = game.realtime_tick(this_turn_ms)
    end
  end

  if state.update or update then
    buffer.write_buf()
    -- with this flashes are gone, but without it picked up items linger
    -- love_cursor.write_cursor()
    buffer.animations()
    state.update = false

    if profile then
      love.report = love.profiler.report(20)
      love.profiler.reset()
    end
  end
  love_async.on_update()
end

local function handle_input(update, is_paused)
  if update and not is_paused then
    if state.running then
      game.turn_logic()
    end
    state.update = true
  end
  paused = is_paused
  -- state change only, no game tick
end

local function dead(key)
  if not state.running then
    if key == "escape" or key == "q" then
      love.event.quit()
    else
      message.notify("The game is over. 'esc' to quit.")
    end
    return true
  else
    return false
  end
end

--- for special characters only
function love.keypressed(key)
  if not dead(key) then
    handle_input(love_keymaps.keypressed(key))
  end
end

function love.textinput(key)
  if not dead(key) then
    handle_input(love_keymaps.textinput(key))
  end
end
