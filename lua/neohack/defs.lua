--- the definitions of the game pieces and movements
---

local moves = require("neohack.moves")
local Entity = require("neohack.entity")
local Def = require("neohack.def")
local generated_defs = require("neohack.generated_defs")
local utils = require("neohack.utils")
local constant_defs = require("neohack.constant_defs")

local M = {}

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
    view_distance = 2,
  }),
  p = Def.new({
    type = Def.DefType.item,
    char = "p",
    name = "pork_sword",
    damage = 3,
    durability = 5,
    hit_rate = 0.69,
    health = 2,
    block_vision = false,
    vision = 0.1,
    randomness = 0.5,
    view_distance = 6,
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
    view_distance = 10,
  }),
  ["!"] = Def.new({
    type = Def.DefType.item,
    char = "!",
    name = "long_sword",
    damage = 5,
    durability = 10,
    hit_rate = 0.8,
    block_vision = false,
    vision = 0,
    randomness = 0.01,
    view_distance = 10,
  }),
  l = Def.new({
    type = Def.DefType.item,
    char = "l",
    name = "wooden_leg",
    damage = 3,
    durability = 4,
    hit_rate = 0.6,
    health = 0.1,
    block_vision = false,
    vision = 0.1,
    randomness = 0.7,
    view_distance = 6,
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
    view_distance = 6,
  }),

  [constant_defs.enemy_corpse] = Def.new({
    type = Def.DefType.item,
    char = constant_defs.enemy_corpse,
    name = "unknown_corpse",
    damage = 0,
    durability = 2,
    hit_rate = 0.5,
    health = 0.5,
    block_vision = false,
    vision = 0.5,
    randomness = 0.8,
    view_distance = 2,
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
    view_distance = 1,
  }),
  ["|"] = Def.new({
    type = Def.DefType.terrain,
    char = "|",
    name = "pole",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
    view_distance = 1,
  }),
  ["_"] = Def.new({
    type = Def.DefType.terrain,
    char = "_",
    name = "stick",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
    view_distance = 1,
  }),
  ["-"] = Def.new({
    type = Def.DefType.terrain,
    char = "-",
    name = "railing",
    damage = 0,
    hit_rate = 0.5,
    block_vision = true,
    vision = 1,
    view_distance = 1,
  }),
  o = Def.new({
    type = Def.DefType.terrain,
    char = "o",
    name = "small_hole",
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 1,
    view_distance = 1,
  }),
  ["0"] = Def.new({
    type = Def.DefType.terrain,
    char = "0",
    name = "snake_pit",
    damage = 3,
    hit_rate = 0.9,
    block_vision = false,
    vision = 0.7,
    view_distance = 1,
  }),
}

M.enemy_defs = {
  s = Def.new({
    type = Def.DefType.enemy,
    char = "S",
    name = "snake",
    health = 3,
    moves = moves.four,
    randomness = 0.3,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.2,
    view_distance = 8,
    durability = 2,
    speed = 0.5,
  }),
  r = Def.new({
    type = Def.DefType.enemy,
    char = "R",
    name = "rat",
    health = 1,
    moves = moves.eight,
    randomness = 0.8,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.6,
    view_distance = 12,
    durability = 2,
    speed = 0.3,
  }),
  g = Def.new({
    type = Def.DefType.enemy,
    char = "G",
    name = "goblin",
    health = 8,
    moves = moves.four,
    randomness = 0.2,
    damage = 2,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.7,
    view_distance = 9,
    durability = 6,
    speed = 3,
  }),
  f = Def.new({
    type = Def.DefType.enemy,
    char = "F",
    name = "frog",
    health = 1,
    moves = moves.jump,
    randomness = 0.4,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.3,
    view_distance = 3,
    durability = 1,
    speed = 1.2,
  }),
  b = Def.new({
    type = Def.DefType.enemy,
    char = "B",
    name = "bat",
    health = 2,
    moves = moves.diag,
    randomness = 0.9,
    damage = 1,
    hit_rate = 0.5,
    block_vision = false,
    vision = 0.1,
    view_distance = 3,
    durability = 1,
    speed = 0.9,
  }),
  ["="] = Def.new({
    type = Def.DefType.enemy,
    char = "=",
    name = "haunted_log",
    health = 1,
    moves = moves.sideways,
    randomness = 0.0,
    damage = 1,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.1,
    view_distance = 1,
    durability = 10,
    speed = 0.5,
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
    view_distance = 1,
    durability = 1,
    speed = 2.3,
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
    view_distance = 1,
    durability = 1,
    speed = 1.3,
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
    view_distance = 1,
    durability = 4,
    speed = 2.3,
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
    view_distance = 3,
    durability = 2,
    speed = 0.9,
  }),
  A = Def.new({
    type = Def.DefType.enemy,
    char = "A",
    name = "cheese_wizzard",
    health = 11,
    moves = moves.diag,
    randomness = 0.9,
    damage = 3,
    hit_rate = 0.5,
    block_vision = true,
    vision = 0.9,
    view_distance = 5,
    durability = 6,
    speed = 2.9,
  }),
}

M.floor = Def.new({
  type = Def.DefType.floor,
  name = "floor",
  char = constant_defs.floor_char,
  block_vision = false,
  vision = -0.5,
  view_distance = 1,
})
M.down = Def.new({
  type = Def.DefType.terrain,
  char = ">",
  name = "down",
  damage = 0,
  hit_rate = 0.0,
  block_vision = false,
  vision = 1.0,
  view_distance = 1,
})
M.up = Def.new({
  type = Def.DefType.terrain,
  char = "<",
  name = "up",
  damage = 0,
  hit_rate = 0.0,
  block_vision = false,
  vision = 1.0,
  view_distance = 1,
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
  view_distance = 1,
})

---comment
---@param defs Def
---@return Entity
M.new_random_of_type = function(defs, row, col)
  local random_key = utils.random_key(defs)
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
  elseif math.random() < 0.05 then
    entity = M.new_random_of_type(M.enemy_defs, row, col)
    table.insert(entity.inventory.items, M.new_random_of_type(M.item_defs, 0, 0))
    -- elseif math.random() < 0.001 then
    --   entity = M.new_down(row, col)
  elseif math.random() < 0.005 then
    entity = Entity.new(M.tome, row, col)
    entity.speak.spell = generated_defs.generate_spell()
  elseif math.random() < 0.02 then
    entity = Entity.new(generated_defs.generate_item(), row, col)
  elseif math.random() < 0.005 then
    entity = Entity.new(generated_defs.generate_enemy(), row, col)
    table.insert(entity.inventory.items, M.new_random_of_type(M.item_defs, 0, 0))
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
    local entity = Entity.new(enemy, row, col)
    table.insert(entity.inventory.items, M.new_random_of_type(M.item_defs, 0, 0))
    return entity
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
  local new_floor = Entity.new(M.floor, row, col)
  return new_floor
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
  return Entity.new(M.player_corpse, row, col)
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
    view_distance = 1,
  })
  return Entity.new(def, row, col)
end

return M
