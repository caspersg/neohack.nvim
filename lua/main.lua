local ROT = require("lib.rotLove.rot")
-- local utils = require("neohack.utils")

-- fake a global vim for now
vim = {
  api = {
    nvim_create_namespace = function() end,
    nvim_create_augroup = function() end,
    nvim_command = function() end,
  },
}

local viewX = 60
local viewY = 100
local generations = 10000

local Player = require("neohack.player")
local state = require("neohack.state")
local map = require("neohack.map")
local constant_defs = require("neohack.constant_defs")
local generated_defs = require("neohack.generated_defs")

local generated_map

---@type Display
local f = nil
---@type Rogue
local rog = nil

-- function love.draw()
--   local key = utils.random_key({ a = 1, b = 2 })
--   love.graphics.print("Hello World " .. key, 400, 300)
-- end

local function write_buf(cells)
  -- local lines = {}
  for row_index, row in ipairs(cells) do
    -- local value = {}
    for col_index, entity in ipairs(row) do
      if entity.movement.visible then
        -- if not state.player.vision:can_see(entity) then
        --   if state.debug then
        --     table.insert(value, "^")
        --   else
        --     table.insert(value, " ")
        --   end
        -- else
        -- table.insert(value, entity.movement.char)
        f:write(entity.movement.char, row_index, col_index)
        -- end
      elseif entity.movement.seen then
        -- table.insert(value, entity.movement.char)
        f:write(entity.movement.char, row_index, col_index)
      else
        -- table.insert(value, constant_defs.not_visible)
        f:write(constant_defs.not_visible, row_index, col_index)
      end
    end
    -- lines[row_index] = table.concat(value)
  end
  -- vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
end

function love.draw()
  f:draw()
end

-- local function calbak(x, y, val)
--   f:write(val == 1 and "#" or ".", x, y)
-- end

function love.load()
  f = ROT.Display(viewY, viewX)
  -- rog = ROT.Map.Rogue(f:getWidth(), f:getHeight())
  -- rog:create(calbak)

  state.init_state(Player.new())
  generated_defs.init()
  generated_map = map.generate_new_map(viewY, viewX, generations)
  write_buf(generated_map)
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
