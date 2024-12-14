--- the definitions of the game pieces and movements
---

local Moves = require("neohack.moves")
local Entity = require("neohack.entity")
local Def = require("neohack.def")

local M = {}

M.dodge_rate = 0.3

M.slap = {
  name = "slap",
  damage = 1,
  hit_rate = 0.5,
  block_vision = false,
}

M.item_defs = {
  ["$"] = {
    char = "$",
    name = "coin",
    damage = 1,
    hit_rate = 0.6,
    block_vision = false,
  },
  p = {
    char = "p",
    name = "pork sword",
    damage = 3,
    hit_rate = 0.69,
    block_vision = false,
  },
  u = {
    char = "u",
    name = "magnet",
    damage = 1,
    hit_rate = 0.7,
    block_vision = false,
  },
  ["!"] = {
    char = "!",
    name = "long sword",
    damage = 5,
    hit_rate = 0.8,
    block_vision = false,
  },
  l = {
    char = "l",
    name = "wooden leg",
    damage = 3,
    hit_rate = 0.6,
    block_vision = false,
  },
  ["+"] = {
    char = "+",
    name = "plus",
    damage = 0,
    hit_rate = 0.5,
    health = 1,
    block_vision = false,
  },
}

M.terrain_defs = {
  ["#"] = {
    char = "#",
    name = "wall",
    damage = 0,
    block_vision = true,
  },
  ["|"] = {
    char = "|",
    name = "pole",
    damage = 0,
    block_vision = true,
  },
  ["_"] = {
    char = "_",
    name = "stick",
    damage = 0,
    block_vision = true,
  },
  ["-"] = {
    char = "-",
    name = "railing",
    damage = 0,
    block_vision = true,
  },
  o = {
    char = "o",
    name = "small hole",
    damage = 1,
    block_vision = false,
  },
  ["0"] = {
    char = "0",
    name = "snake pit",
    damage = 3,
    block_vision = false,
  },
}

M.enemy_defs = {
  s = {
    char = "s",
    name = "snake",
    health = 3,
    moves = Moves.four,
    randomness = 0.3,
    damage = 1,
    block_vision = false,
  },
  r = {
    char = "r",
    name = "rat",
    health = 1,
    moves = Moves.eight,
    randomness = 0.8,
    damage = 1,
    block_vision = false,
  },
  g = {
    char = "g",
    name = "goblin",
    health = 8,
    moves = Moves.four,
    randomness = 0.2,
    damage = 2,
    block_vision = true,
  },
  f = {
    char = "f",
    name = "frog",
    health = 1,
    moves = Moves.jump,
    randomness = 0.4,
    damage = 1,
    block_vision = false,
  },
  b = {
    char = "b",
    name = "bat",
    health = 2,
    moves = Moves.diag,
    randomness = 0.9,
    damage = 1,
    block_vision = false,
  },
  ["="] = {
    char = "=",
    name = "haunted log",
    health = 1,
    moves = Moves.sideways,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ["("] = {
    char = "(",
    name = "boom",
    health = 1,
    moves = Moves.left,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  [")"] = {
    char = ")",
    name = "boom",
    health = 2,
    moves = Moves.right,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ['"'] = {
    char = '"',
    name = "spikes",
    health = 2,
    moves = Moves.vert,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ["*"] = {
    char = "*",
    name = "ball",
    health = 2,
    moves = Moves.diag,
    randomness = 0.5,
    damage = 0,
    block_vision = false,
  },
  A = {
    char = "A",
    name = "cheese wizzard",
    health = 11,
    moves = Moves.diag,
    randomness = 0.9,
    damage = 3,
    block_vision = true,
  },
}

M.player = "@"
M.player_corpse = "X"
M.enemy_corpse = "x"
M.floor = " "
M.not_visible = "."

M.hidden_highlight = "LineNr"
M.item_highlight = "Directory"
M.enemy_highlight = "ErrorMsg"
M.hit_by_highlight = "CurSearch"
M.hitting_highlight = "Search"
M.missing_highlight = "Question"
M.cursor_hit_highlight = { bg = "#8f1122" }
M.cursor_dodge_highlight = { bg = "#8f5d11" }

---comment
---@param defs Def
---@return Entity
M.new_random_of_type = function(defs, row, col)
  local keys = {}
  for key in pairs(defs) do
    table.insert(keys, key)
  end
  local random_key = keys[math.random(1, #keys)]
  local entity = Entity.new(defs[random_key], row, col)
  return entity
end

---comment
---@return Entity
M.new_random_entity = function(row, col)
  local entity = M.new_floor(row, col)
  if math.random() < 0.1 then
    entity = M.new_random_of_type(M.terrain_defs, row, col)
  elseif math.random() < 0.03 then
    entity = M.new_random_of_type(M.item_defs, row, col)
  elseif math.random() < 0.01 then
    entity = M.new_random_of_type(M.enemy_defs, row, col)
  end
  return entity
end

---comment
---@param char string
---@return Def
M.get_def_from = function(char)
  return M.item_defs[char] or M.enemy_defs[char] or M.terrain_defs[char]
end

---comment
---@param char any
---@param row integer
---@param col integer
---@return Def
M.new_entity_from_char = function(char, row, col)
  local enemy = M.enemy_defs[char]
  if enemy then
    return Entity.new(enemy, row, col)
  end
  local def = M.get_def_from(char)
  if def then
    return Entity.new(def, row, col)
  end
  return M.new_unknown(row, col, char)
end

---comment
---@param row integer
---@param col integer
---@return Entity
M.new_floor = function(row, col)
  local def = Def.new({
    type = "floor",
    name = "floor",
    char = M.floor,
    block_vision = false,
  })
  return Entity.new(def, row, col)
end

---comment
---@param row integer
---@param col integer
---@param char string
---@return Entity
M.new_unknown = function(row, col, char)
  local def = Def.new({
    type = "terrain",
    name = "unknown",
    char = char,
    block_vision = false,
    damage = 0,
  })
  return Entity.new(def, row, col)
end

---comment
---@param row integer
---@param col integer
---@return Entity
M.new_player_corpse = function(row, col)
  local def = Def.new({
    type = "terrain",
    name = "player corpse",
    char = M.player_corpse,
    block_vision = false,
  })
  return Entity.new(def, row, col)
end

return M
