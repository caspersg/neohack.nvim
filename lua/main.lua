local ROT = require("lib.rotLove.rot")
local Rogue = require("lib.rotLove.rot.map.rogue")
local Display = require("lib.rotLove.rot.display")
-- local utils = require("neohack.utils")

---@type Display
local f = nil
---@type Rogue
local rog = nil

-- function love.draw()
--   local key = utils.random_key({ a = 1, b = 2 })
--   love.graphics.print("Hello World " .. key, 400, 300)
-- end

function love.draw()
  f:draw()
end

local function calbak(x, y, val)
  f:write(val == 1 and "#" or ".", x, y)
end

function love.load()
  f = Display(80, 24)
  -- rog = ROT.Map.Rogue(f:getWidth(), f:getHeight())
  rog = Rogue(f:getWidth(), f:getHeight())
  rog:create(calbak)
end

local update = false

function love.update()
  if update then
    update = false
    rog:create(calbak)
  end
end

function love.keypressed(key)
  update = true
end
