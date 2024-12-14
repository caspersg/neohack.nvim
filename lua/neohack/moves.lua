local Move = require("neohack.move")
local M = {}

---@type table<string, Move>
M.directions = {
  k = Move.new({ dir = "up", row = -1, col = 0 }),
  j = Move.new({ dir = "down", row = 1, col = 0 }),
  h = Move.new({ dir = "left", row = 0, col = -1 }),
  l = Move.new({ dir = "right", row = 0, col = 1 }),
}

---comment
---@return Move[]
M.four = {
  M.directions.k,
  M.directions.j,
  M.directions.h,
  M.directions.l,
  Move.new({ dir = "stay", row = 0, col = 0 }),
}

---comment
---@return Move[]
M.eight = {
  M.directions.k,
  M.directions.j,
  M.directions.h,
  M.directions.l,
  Move.new({ dir = "upleft", row = -1, col = -1 }),
  Move.new({ dir = "upright", row = -1, col = 1 }),
  Move.new({ dir = "downleft", row = 1, col = -1 }),
  Move.new({ dir = "downright", row = 1, col = 1 }),
  -- Move.new { dir = "stay", row = 0, col = 0 },
}

---comment
---@return Move[]
M.jump = {
  Move.new({ dir = "up", row = -2, col = 0 }),
  Move.new({ dir = "down", row = 2, col = 0 }),
  Move.new({ dir = "left", row = 0, col = -2 }),
  Move.new({ dir = "right", row = 0, col = 2 }),
  Move.new({ dir = "stay", row = 0, col = 0 }),
}

---comment
---@return Move[]
M.diag = {
  Move.new({ dir = "upleft", row = -1, col = -1 }),
  Move.new({ dir = "upright", row = -1, col = 1 }),
  Move.new({ dir = "downleft", row = 1, col = -1 }),
  Move.new({ dir = "downright", row = 1, col = 1 }),
}

---comment
---@return Move[]
M.sideways = {
  M.directions.h,
  M.directions.l,
}

---comment
---@return Move[]
M.vert = {
  M.directions.k,
  M.directions.j,
}

---comment
---@return Move[]
M.left = {
  M.directions.h,
}

---comment
---@return Move[]
M.right = {
  M.directions.l,
}

return M
