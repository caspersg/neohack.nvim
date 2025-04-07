-- local utils = require("neohack.utils")

-- fake a global vim for now
vim = {
  api = {
    nvim_create_namespace = function() end,
    nvim_create_augroup = function() end,
    nvim_command = function() end,
  },
}

local generations = 10000

local Player = require("neohack.player")
local state = require("neohack.state")
local map = require("neohack.map")
local generated_defs = require("neohack.generated_defs")
local render = require("neohack.love2d.render")
local game = require("neohack.game")
local message = require("neohack.message")
local buffer = require("neohack.buffer")

local generated_map

---@type Rogue
local rog = nil

local viewX = 60
local viewY = 100

-- function love.draw()
--   local key = utils.random_key({ a = 1, b = 2 })
--   love.graphics.print("Hello World " .. key, 400, 300)
-- end

function love.draw()
  render.f:draw()
end

-- local function calbak(x, y, val)
--   f:write(val == 1 and "#" or ".", x, y)
-- end

function love.load()
  -- equivalent to lua/neohack/init.lua
  -- rog = ROT.Map.Rogue(f:getWidth(), f:getHeight())
  -- rog:create(calbak)

  -- TODO: setup love2d equivalent
  game.open_ui = function() end
  message.notify_func = function(...)
    print({ ... })
  end

  -- equivalent to lua/neohack/game.lua:22
  state.init_state(Player.new())
  generated_defs.init()
  generated_map = map.generate_new_map(viewY, viewX, generations)
  render.init(viewY, viewX)
  render.write_buf(generated_map)
end

local update = false

function love.update()
  if update then
    update = false
    -- rog:create(calbak)
    generated_map = map.generate_new_map(viewY, viewX, generations)
  end
end

function love.keypressed(key)
  update = true
end
