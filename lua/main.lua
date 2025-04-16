-- local utils = require("neohack.utils")

-- fake a global vim for now
vim = {
  api = {
    nvim_create_namespace = function() end,
    nvim_create_augroup = function() end,
    nvim_command = function() end,
  },
}

local Player = require("neohack.player")
local state = require("neohack.state")
local map = require("neohack.map")
local generated_defs = require("neohack.generated_defs")
local love_render = require("neohack.love2d.render")
local game = require("neohack.game")
local message = require("neohack.message")
local defs = require("neohack.defs")
local actions = require("neohack.actions")
local api = require("neohack.api")
local love_cursor = require("neohack.love2d.cursor")
local buffer = require("neohack.buffer")
local love_keymaps = require("neohack.love2d.keymaps")
local love_async = require("neohack.love2d.async")

local generated_map

---@type Rogue
local rog = nil

local rows = 50
local cols = 100
local generations = 10000
local messageX = 10

-- function love.draw()
--   local key = utils.random_key({ a = 1, b = 2 })
--   love.graphics.print("Hello World " .. key, 400, 300)
-- end

function love.draw()
  love_render.f:draw()
end

-- local function calbak(x, y, val)
--   f:write(val == 1 and "#" or ".", x, y)
-- end

local function init()
  -- equivalent to lua/neohack/init.lua
  -- rog = ROT.Map.Rogue(f:getWidth(), f:getHeight())
  -- rog:create(calbak)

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

  love_cursor.init()
end

local function start_game()
  -- equivalent to lua/neohack/game.lua:22
  game.start_game()
  -- state.init_state(Player.new())
  -- generated_defs.init()
  -- generated_map = map.generate_new_map(rows, cols, generations)
  -- api.render.write_buf(buffer.cells_to_render(generated_map))
  --
  -- state.entity_generator.new_floor = defs.new_floor
  -- state.entity_generator.new_entity_from_char = defs.new_entity_from_char
  -- state.scan_area = map.scan_area
  -- state.get_visible_entities = map.get_visible_entities
  --
  -- state.player.handle_down = game.handle_down
  -- state.player.handle_up = game.handle_up
  -- message.notify("New game started.")
  -- actions.actions.help()
end

function love.load()
  init()
  start_game()
end

local update = false

function love.update()
  if update then
    -- rog:create(calbak)
    -- generated_map = map.generate_new_map(viewY, viewX, generations)
    game.handle_moved()

    love_cursor.write_cursor()
    update = false
  end
  love_async.on_update()
end

function love.keypressed(key)
  love_keymaps.keypress(key)
  update = true
end
