---
--- @class Move
--- @field dir string
--- @field row integer
--- @field col integer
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
---@param targetRow integer
---@param targetCol integer
---@return integer distance
function Move:manhattan_distance(targetRow, targetCol)
  return math.abs(self.row - targetRow) + math.abs(self.col - targetCol)
end

return Move
