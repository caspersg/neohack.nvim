local Def = require("neohack.def")
local Move = require("neohack.move")

--- @class Entity : Def
--- @field row integer
--- @field col integer
--- @field hit_highlight string
--- @field visible boolean
local Entity = setmetatable({}, { __index = Def })
Entity.__index = Entity

---comment
---@param def Def a def
---@param row integer
---@param col integer
---@return Entity
function Entity.new(def, row, col)
  ---@class Entity
  local instance = Def.new(def)
  setmetatable(instance, Entity)
  -- if def.row < 1 or def.col < 1 then
  --   error("Invalid cell coordinates " .. def.row .. " " .. def.col)
  -- end
  instance.row = row
  instance.col = col
  instance.visible = true
  instance.hit_highlight = nil
  return instance
end

---comment
---@param row integer
---@param col integer
---@return Move[] sorted moves sorted by closest, moves are still relative
function Entity:moves_by_distance(row, col)
  ---@type Move[]
  local moves_with_distances = {}
  for _, move in pairs(self.moves) do
    local distance = move.manhattan_distance(self.row + move.row, self.col + move.col, row, col)
    table.insert(moves_with_distances, Move.new({ dir = move.dir, row = move.row, col = move.col, dist = distance }))
  end
  table.sort(moves_with_distances, function(a, b)
    return a.dist < b.dist
  end)
  return moves_with_distances
end

Entity.item_highlight = "Directory"
Entity.enemy_highlight = "ErrorMsg"

---comment
---@return string | nil
function Entity:highlight()
  if self.type == Def.DefType.item then
    return Entity.item_highlight
  elseif self.type == Def.DefType.enemy then
    return Entity.enemy_highlight
  else
    return nil
  end
end

return Entity
