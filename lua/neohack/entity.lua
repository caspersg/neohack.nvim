local Def = require("neohack.def")
local Move = require("neohack.move")

--- @class Entity : Def
--- @field row integer
--- @field col integer
--- @field hit_highlight string
--- @field visible boolean
--- @field seen boolean seen before by player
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
  instance.seen = false
  instance.hit_highlight = nil
  instance.highlight_group = Entity.create_highlight(instance)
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

Entity.create_highlight = function(instance)
  local color = Entity.generate_color(instance)
  local highlight_group = instance.name:gsub("[^%w]", "_")
  vim.api.nvim_command("highlight " .. highlight_group .. " guifg=" .. color)
  return highlight_group
end

--- Convert a number to a value between 0 and 255 for color calculation
--- @param num number
--- @return number
local function normalize(num, max_value)
  if not num then
    return 0
  end
  return math.floor((num / max_value) * 255)
end

--- Generate a color based on the values of a Def
--- @param def Def
--- @return string
Entity.generate_color = function(def)
  -- Normalize attributes to create RGB values
  local health = normalize(def.health or 0, 10)
  local durability = normalize(def.durability or 0, 10)
  local damage = normalize(def.damage or 0, 10)
  local hit_rate = normalize(def.hit_rate or 1, 1)
  local randomness = normalize(def.randomness or 0, 1)
  local vision = normalize(def.vision or 10, 1)

  -- Calculate RGB values
  local red = math.min(255, hit_rate + damage)
  local green = math.min(255, health + durability)
  local blue = math.min(255, randomness + vision)

  -- Convert RGB to hex
  local color = string.format("#%02X%02X%02X", red, green, blue)
  return color
end

---comment
---@return string | nil
function Entity:get_highlight()
  return self.highlight_group
end

return Entity
