local message = require("neohack.message")
local state = require("neohack.state")
local buffer = require("neohack.buffer")
local Health = require("neohack.components.health")
local Inventory = require("neohack.components.inventory")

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
  return { name = "long_sword", damage = 3, hit_rate = 1.5, durability = 10 }
end

M.bad_weapon = function()
  return { name = "long_sword", damage = 3, hit_rate = 0.01, durability = 2 }
end

M.entity = function(name)
  local it = {
    name = name,
    vision = 0.5,
    inventory = Inventory.new(),
  }
  it.health = Health.new(it, 10)
  return it
end

return M
