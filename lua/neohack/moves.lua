local Move = require("neohack.move")
local M = {}

---No moves
M.still = {
  Move.new({ dir = "stay", row = 0, col = 0 }),
}

---comment
---@return Move[]
M.four = {
  Move.directions.k,
  Move.directions.j,
  Move.directions.h,
  Move.directions.l,
  Move.new({ dir = "stay", row = 0, col = 0 }),
}

---comment
---@return Move[]
M.eight = {
  Move.directions.k,
  Move.directions.j,
  Move.directions.h,
  Move.directions.l,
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
  Move.directions.h,
  Move.directions.l,
}

---comment
---@return Move[]
M.vert = {
  Move.directions.k,
  Move.directions.j,
}

---comment
---@return Move[]
M.left = {
  Move.directions.h,
}

---comment
---@return Move[]
M.right = {
  Move.directions.l,
}

return M
