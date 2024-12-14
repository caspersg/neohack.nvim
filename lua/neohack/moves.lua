local Move = require("neohack.move")
local M = {}

---comment
---@param mover Entity
---@return Move[]
M.four = function(mover)
  return {
    Move.new({ dir = "up", row = mover.row - 1, col = mover.col }),
    Move.new({ dir = "down", row = mover.row + 1, col = mover.col }),
    Move.new({ dir = "left", row = mover.row, col = mover.col - 1 }),
    Move.new({ dir = "right", row = mover.row, col = mover.col + 1 }),
    Move.new({ dir = "stay", row = mover.row, col = mover.col }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.eight = function(mover)
  return {
    Move.new({ dir = "up", row = mover.row - 1, col = mover.col }),
    Move.new({ dir = "upleft", row = mover.row - 1, col = mover.col - 1 }),
    Move.new({ dir = "upright", row = mover.row - 1, col = mover.col + 1 }),
    Move.new({ dir = "down", row = mover.row + 1, col = mover.col }),
    Move.new({ dir = "downleft", row = mover.row + 1, col = mover.col - 1 }),
    Move.new({ dir = "downright", row = mover.row + 1, col = mover.col + 1 }),
    Move.new({ dir = "left", row = mover.row, col = mover.col - 1 }),
    Move.new({ dir = "right", row = mover.row, col = mover.col + 1 }),
    -- Move.new { dir = "stay", row = mover.row, col = mover.col },
  }
end

---comment
---@param mover Entity
---@return Move[]
M.jump = function(mover)
  return {
    Move.new({ dir = "up", row = mover.row - 2, col = mover.col }),
    Move.new({ dir = "down", row = mover.row + 2, col = mover.col }),
    Move.new({ dir = "left", row = mover.row, col = mover.col - 2 }),
    Move.new({ dir = "right", row = mover.row, col = mover.col + 2 }),
    Move.new({ dir = "stay", row = mover.row, col = mover.col }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.diag = function(mover)
  return {
    Move.new({ dir = "upleft", row = mover.row - 1, col = mover.col - 1 }),
    Move.new({ dir = "upright", row = mover.row - 1, col = mover.col + 1 }),
    Move.new({ dir = "downleft", row = mover.row + 1, col = mover.col - 1 }),
    Move.new({ dir = "downright", row = mover.row + 1, col = mover.col + 1 }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.sideways = function(mover)
  return {
    Move.new({ dir = "left", row = mover.row, col = mover.col - 1 }),
    Move.new({ dir = "right", row = mover.row, col = mover.col + 1 }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.vert = function(mover)
  return {
    Move.new({ dir = "up", row = mover.row - 1, col = mover.col }),
    Move.new({ dir = "down", row = mover.row + 1, col = mover.col }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.left = function(mover)
  return {
    Move.new({ dir = "left", row = mover.row, col = mover.col - 1 }),
  }
end

---comment
---@param mover Entity
---@return Move[]
M.right = function(mover)
  return {
    Move.new({ dir = "right", row = mover.row, col = mover.col + 1 }),
  }
end

return M
