--- ability to move, and visibility
---

---@class Movement
---@field parent Entity
---@field char string
---@field moves Move[]|nil
---@field row integer
---@field col integer
---@field visible boolean
---@field scared number
---@field seen boolean
---@field block_vision boolean
local Movement = {}
Movement.__index = Movement
Movement.__name = "Movement"

---comment
---@param parent Entity
---@param char string
---@param moves Move[]
---@param row integer
---@param col integer
---@param block_vision boolean
---@return Movement
function Movement.new(parent, char, moves, row, col, block_vision)
  local instance = {
    parent = parent,

    char = char,
    moves = moves,
    row = row,
    col = col,
    visible = true,
    scared = 0.01,
    seen = false,
    --TODO: make this a number
    block_vision = block_vision,
  }
  setmetatable(instance, Movement)
  return instance
end

return Movement
