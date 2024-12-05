--- the overall game
---

local M = {
  state = nil,
}

M.init_state = function()
  M.inventory = {
    -- a stack of items, most recently picked up will be used
    items = {},
    health = 10,
    bodies = {},
  }
  M.prev_cursor = { row = 1, col = 1 }
  M.enemies = {}
end

--- get the enemy that has the position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return integer|nil index
---@return unknown|nil enemy
M.get_enemy = function(row, col)
  for index, value in ipairs(M.enemies) do
    if value.row == row and value.col == col then
      -- print("got enemy " .. index .. " " .. vim.inspect(value))
      return index, value
    end
  end
  return nil, nil
  -- error("enemy not found at " .. row .. " " .. col)
end

return M
