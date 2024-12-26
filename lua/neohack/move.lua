---
--- @class Move
--- @field dir string
--- @field row integer relative row
--- @field col integer relative col
--- @field dist integer? distance from some target
---
local Move = {}
Move.__index = Move

function Move.new(args)
  local instance = setmetatable({}, Move)
  instance.dir = args.dir
  instance.row = args.row
  instance.col = args.col
  instance.dist = args.dist
  return instance
end

---comment
---@param mover_row integer
---@param mover_col integer
---@param target_row integer
---@param target_col integer
---@return integer distance
function Move.manhattan_distance(mover_row, mover_col, target_row, target_col)
  return math.abs(mover_row - target_row) + math.abs(mover_col - target_col)
end

---The player directions
---@type table<string, Move>
Move.directions = {
  k = Move.new({ dir = "up", row = -1, col = 0 }),
  j = Move.new({ dir = "down", row = 1, col = 0 }),
  h = Move.new({ dir = "left", row = 0, col = -1 }),
  l = Move.new({ dir = "right", row = 0, col = 1 }),
}
return Move
