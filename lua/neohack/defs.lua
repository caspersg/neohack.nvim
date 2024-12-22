--- the definitions of the game pieces and movements
---

local moves = require("neohack.moves")
local Entity = require("neohack.entity")
local Def = require("neohack.def")
local generated_defs = require("neohack.generated_defs")
local state = require("neohack.state")

local M = {}

M.player = "@"
M.enemy_corpse = "x"
M.player_corpse = "X"
M.not_visible = "."

M.slap = Def.new({
  type = Def.DefType.item,
  name = "slap",
  char = "slap", -- TODO: is this needed?
  damage = 1,
  durability = 10,
  hit_rate = 0.5,
  block_vision = false,
})

---@type table<string, Def>
M.item_defs = {
  ["$"] = Def.new({
    type = Def.DefType.item,
    char = "$",
    name = "coin",
    damage = 1,
    durability = 10,
    hit_rate = 0.6,
    block_vision = false,
    vision = 0,
    randomness = 0.1,
  }),
  p = Def.new({
    type = Def.DefType.item,
    char = "p",
    name = "pork sword",
    damage = 3,
    durability = 5,
    hit_rate = 0.69,
    health = 2,
    block_vision = false,
    vision = 0.1,
    randomness = 0.5,
  }),
  u = Def.new({
    type = Def.DefType.item,
    char = "u",
    name = "magnet",
    damage = 1,
    durability = 10,
    hit_rate = 0.7,
    block_vision = false,
    vision = 0.5,
    randomness = 0.01,
  }),
  ["!"] = Def.new({
    type = Def.DefType.item,
    char = "!",
    name = "long sword",
    damage = 5,
    durability = 10,
    hit_rate = 0.8,
    block_vision = false,
    vision = 0,
    randomness = 0.01,
  }),
  l = Def.new({
    type = Def.DefType.item,
    char = "l",
    name = "wooden leg",
    damage = 3,
    durability = 4,
    hit_rate = 0.6,
    health = 0.1,
    block_vision = false,
    vision = 0.1,
    randomness = 0.7,
  }),

  -- TODO: add wizard eye

  ["+"] = Def.new({
    type = Def.DefType.item,
    char = "+",
    name = "plus",
    damage = 0,
    durability = 10,
    hit_rate = 0.5,
    health = 2,
    block_vision = false,
    vision = 0,
    randomness = 0.01,
  }),

  [M.enemy_corpse] = Def.new({
    type = Def.DefType.item,
    char = M.enemy_corpse,
    name = "corpse",
    damage = 0,
    durability = 2,
    hit_rate = 0.5,
    health = 0.5,
    block_vision = false,
    vision = 0.5,
    randomness = 0.8,
  }),
  [M.player_corpse] = Def.new({
    type = Def.DefType.item,
    name = "player corpse",
    char = "X",
    damage = 0,
    durability = 5,
    hit_rate = 0.5,
    health = 0.5,
    block_vision = false,
    vision = 0.5,
    randomness = 0.01,
  }),
}

M.terrain_defs = {
  ["#"] = Def.new({
    type = Def.DefType.terrain,
    char = "#",
    name = "wall",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
  }),
  ["|"] = Def.new({
    type = Def.DefType.terrain,
    char = "|",
    name = "pole",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
  }),
  ["_"] = Def.new({
    type = Def.DefType.terrain,
    char = "_",
    name = "stick",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
  }),
  ["-"] = Def.new({
    type = Def.DefType.terrain,
    char = "-",
    name = "railing",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
  }),
  o = Def.new({
    type = Def.DefType.terrain,
    char = "o",
    name = "small hole",
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 1,
  }),
  ["0"] = Def.new({
    type = Def.DefType.terrain,
    char = "0",
    name = "snake pit",
    damage = 3,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.7,
  }),
}

M.enemy_defs = {
  s = Def.new({
    type = Def.DefType.enemy,
    char = "s",
    name = "snake",
    health = 3,
    moves = moves.four,
    randomness = 0.3,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.2,
  }),
  r = Def.new({
    type = Def.DefType.enemy,
    char = "r",
    name = "rat",
    health = 1,
    moves = moves.eight,
    randomness = 0.8,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.6,
  }),
  g = Def.new({
    type = Def.DefType.enemy,
    char = "g",
    name = "goblin",
    health = 8,
    moves = moves.four,
    randomness = 0.2,
    damage = 2,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.7,
  }),
  f = Def.new({
    type = Def.DefType.enemy,
    char = "f",
    name = "frog",
    health = 1,
    moves = moves.jump,
    randomness = 0.4,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.3,
  }),
  b = Def.new({
    type = Def.DefType.enemy,
    char = "b",
    name = "bat",
    health = 2,
    moves = moves.diag,
    randomness = 0.9,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.1,
  }),
  ["="] = Def.new({
    type = Def.DefType.enemy,
    char = "=",
    name = "haunted log",
    health = 1,
    moves = moves.sideways,
    randomness = 0.0,
    damage = 1,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.01,
  }),
  ["("] = Def.new({
    type = Def.DefType.enemy,
    char = "(",
    name = "boom",
    health = 1,
    moves = moves.left,
    randomness = 0.0,
    damage = 1,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.01,
  }),
  [")"] = Def.new({
    type = Def.DefType.enemy,
    char = ")",
    name = "boom",
    health = 2,
    moves = moves.right,
    randomness = 0.0,
    damage = 1,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.01,
  }),
  ['"'] = Def.new({
    type = Def.DefType.enemy,
    char = '"',
    name = "spikes",
    health = 2,
    moves = moves.vert,
    randomness = 0.0,
    damage = 1,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.01,
  }),
  ["*"] = Def.new({
    type = Def.DefType.enemy,
    char = "*",
    name = "ball",
    health = 2,
    moves = moves.diag,
    randomness = 0.5,
    damage = 0,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.01,
  }),
  A = Def.new({
    type = Def.DefType.enemy,
    char = "A",
    name = "cheese wizzard",
    health = 11,
    moves = moves.diag,
    randomness = 0.9,
    damage = 3,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.9,
  }),
}

M.floor = Def.new({
  type = Def.DefType.floor,
  name = "floor",
  char = " ",
  block_vision = false,
  vision = -0.5,
})
M.down = Def.new({
  type = Def.DefType.terrain,
  char = ">",
  name = "down",
  damage = 0,
  hit_rate = 0.0,
  block_vision = false,
  vision = 1.0,
})
M.up = Def.new({
  type = Def.DefType.terrain,
  char = "<",
  name = "up",
  damage = 0,
  hit_rate = 0.0,
  block_vision = false,
  vision = 1.0,
})

M.tome = Def.new({
  type = Def.DefType.item,
  char = "&",
  name = "tome",
  damage = 0,
  durability = 10,
  hit_rate = 0.01,
  health = 0,
  block_vision = false,
  vision = 0,
  randomness = 0.99,
})

M.hidden_highlight = "LineNr"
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
  if random_key == M.player_corpse then
    -- don't randomly pick a player corpse
    return M.new_floor(row, col)
  end
  local entity = Entity.new(defs[random_key], row, col)
  return entity
end

---comment
---@return Entity
M.new_random_entity = function(row, col)
  local entity = M.new_floor(row, col)
  if math.random() < 0.05 then
    entity = M.new_random_of_type(M.terrain_defs, row, col)
  elseif math.random() < 0.03 then
    entity = M.new_random_of_type(M.item_defs, row, col)
  elseif math.random() < 0.005 then
    entity = M.new_random_of_type(M.enemy_defs, row, col)
    -- elseif math.random() < 0.001 then
    --   entity = M.new_down(row, col)
  elseif math.random() < 0.01 then
    entity = Entity.new(M.tome, row, col)
    local spell = generated_defs.generate_spell()
    entity.inscription = spell.inscription
    -- register the spell so it will work
    state.spells[spell.inscription] = spell
  elseif math.random() < 0.02 then
    entity = Entity.new(generated_defs.generate_item(), row, col)
  elseif math.random() < 0.005 then
    entity = Entity.new(generated_defs.generate_enemy(), row, col)
  end
  return entity
end

---comment
---@return Entity
M.new_random_item = function(row, col)
  if math.random() < 0.2 then
    return M.new_random_of_type(M.item_defs, row, col)
  else
    return Entity.new(generated_defs.generate_item(), row, col)
  end
end

---comment
---@param char string
---@return Def
M.get_def_from_char = function(char)
  return M.item_defs[char] or M.enemy_defs[char] or M.terrain_defs[char]
end

---comment
---@param char any
---@param row integer
---@param col integer
---@return Entity
M.new_entity_from_char = function(char, row, col)
  if char == M.floor.char then
    return M.new_floor(row, col)
  end
  local enemy = M.enemy_defs[char]
  if enemy then
    return Entity.new(enemy, row, col)
  end
  local def = M.get_def_from_char(char)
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
  return Entity.new(M.floor, row, col)
end

---comment
---@param row integer
---@param col integer
---@return Entity
M.new_up = function(row, col)
  return Entity.new(M.up, row, col)
end

---comment
---@param row integer
---@param col integer
---@return Entity
M.new_down = function(row, col)
  return Entity.new(M.down, row, col)
end

---comment
---@param row integer
---@param col integer
---@return Entity
M.new_player_corpse = function(row, col)
  return Entity.new(M.item_defs[M.player_corpse], row, col)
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

return M
