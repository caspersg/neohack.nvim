local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")
local Inventory = require("neohack.components.inventory")
local Combat = require("neohack.components.combat")
local Sneak = require("neohack.components.sneak")
local Fuse = require("neohack.components.fuse")
local Vision = require("neohack.components.vision")
local Eat = require("neohack.components.eat")
local Movement = require("neohack.components.movement")
local moves = require("neohack.moves")

local M = {}

M.setup_game = function()
  message.notify_func = print
  state.current_floor = 1
  state.current_bufnr = 1
  ---@diagnostic disable-next-line: missing-fields
  buffer.buffers[1] = {
    cells = { {
      {},
    }, {
      {},
    } },
  }
end

M.good_weapon = function()
  return { name = "long_sword", combat = { damage = 3, hit_rate = 1.5, durability = 10 } }
end

M.bad_weapon = function()
  return { name = "long_sword", combat = { damage = 3, hit_rate = 0.01, durability = 2 } }
end

---comment
---@param name any
---@return Entity
M.entity = function(name)
  local it = {
    name = name,
  }
  it.movement = Movement.new(it, name[1], moves.four, 1, 1, false)
  it.inventory = Inventory.new()
  it.health = Health.new(it, 10)
  it.combat = Combat.new(it, 2, 4, 0.5, M.good_weapon)
  it.sneak = Sneak.new(it)
  it.fuse = Fuse.new(it)
  it.eat = Eat.new(it)
  it.vision = Vision.new(it, 0.5)
  return it
end

return M
