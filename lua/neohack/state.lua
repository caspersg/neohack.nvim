--- the overall game
---

local M = {
  --- the player's inventory
  inventory = {
    --- a stack of items, most recently picked up will be used
    items = {},
    --- player health
    health = 0,
    --- list of dead bodies
    bodies = {},
  },
  --- the previous cursor position
  prev_cursor = { row = 1, col = 1 },
  --- list of enemies
  enemies = {},
  --- previous player corpse
  corpse = { row = nil, col = nil, items = {} },
  --- moves counter
  moves = 0,
}

local message = require("neohack.message")

--- Initialize the game state
M.init_state = function()
  M.inventory = {
    -- a stack of items, most recently picked up will be used
    items = {},
    health = 10,
    bodies = {},
  }
  M.prev_cursor = { row = 1, col = 1 }
  M.enemies = {}
  M.moves = 0
end

--- get the enemy that has the position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return integer|nil index
---@return unknown|nil enemy
M.get_enemy = function(row, col)
  for index, value in ipairs(M.enemies) do
    if value.row == row and value.col == col then
      -- message.notify("got enemy " .. index .. " " .. vim.inspect(value))
      return index, value
    end
  end
  return nil, nil
  -- error("enemy not found at " .. row .. " " .. col)
end

return M
