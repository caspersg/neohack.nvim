--- the definitions of the game pieces and movements
---

local M = {}

-- movements
M.moves = {
  four = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "down", row = mover.row + 1, col = mover.col },
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
      { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  eight = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "upleft", row = mover.row - 1, col = mover.col - 1 },
      { dir = "upright", row = mover.row - 1, col = mover.col + 1 },
      { dir = "down", row = mover.row + 1, col = mover.col },
      { dir = "downleft", row = mover.row + 1, col = mover.col - 1 },
      { dir = "downright", row = mover.row + 1, col = mover.col + 1 },
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
      -- { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  jump = function(mover)
    return {
      { dir = "up", row = mover.row - 2, col = mover.col },
      { dir = "down", row = mover.row + 2, col = mover.col },
      { dir = "left", row = mover.row, col = mover.col - 2 },
      { dir = "right", row = mover.row, col = mover.col + 2 },
      { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  diag = function(mover)
    return {
      { dir = "upleft", row = mover.row - 1, col = mover.col - 1 },
      { dir = "upright", row = mover.row - 1, col = mover.col + 1 },
      { dir = "downleft", row = mover.row + 1, col = mover.col - 1 },
      { dir = "downright", row = mover.row + 1, col = mover.col + 1 },
    }
  end,
  sideways = function(mover)
    return {
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
    }
  end,
  vert = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "down", row = mover.row + 1, col = mover.col },
    }
  end,
  left = function(mover)
    return {
      { dir = "left", row = mover.row, col = mover.col - 1 },
    }
  end,
  right = function(mover)
    return {
      { dir = "right", row = mover.row, col = mover.col + 1 },
    }
  end,
}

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
    moves = M.moves.four,
    randomness = 0.3,
    damage = 1,
    block_vision = false,
  },
  r = {
    char = "r",
    name = "rat",
    health = 1,
    moves = M.moves.eight,
    randomness = 0.8,
    damage = 1,
    block_vision = false,
  },
  g = {
    char = "g",
    name = "goblin",
    health = 8,
    moves = M.moves.four,
    randomness = 0.2,
    damage = 2,
    block_vision = true,
  },
  f = {
    char = "f",
    name = "frog",
    health = 1,
    moves = M.moves.jump,
    randomness = 0.4,
    damage = 1,
    block_vision = false,
  },
  b = {
    char = "b",
    name = "bat",
    health = 2,
    moves = M.moves.diag,
    randomness = 0.9,
    damage = 1,
    block_vision = false,
  },
  ["="] = {
    char = "=",
    name = "haunted log",
    health = 1,
    moves = M.moves.sideways,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ["("] = {
    char = "(",
    name = "boom",
    health = 1,
    moves = M.moves.left,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  [")"] = {
    char = ")",
    name = "boom",
    health = 2,
    moves = M.moves.right,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ['"'] = {
    char = '"',
    name = "spikes",
    health = 2,
    moves = M.moves.vert,
    randomness = 0.0,
    damage = 1,
    block_vision = true,
  },
  ["*"] = {
    char = "*",
    name = "ball",
    health = 2,
    moves = M.moves.diag,
    randomness = 0.5,
    damage = 0,
    block_vision = false,
  },
  A = {
    char = "A",
    name = "cheese wizzard",
    health = 11,
    moves = M.moves.diag,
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

M.pick_random = function(def)
  local keys = {}
  for key in pairs(def) do
    table.insert(keys, key)
  end
  local random_key = keys[math.random(1, #keys)]
  local char = def[random_key].char
  return char
end

M.pick_random_char = function()
  local char = M.floor
  if math.random() < 0.1 then
    char = M.pick_random(M.terrain_defs)
  elseif math.random() < 0.03 then
    char = M.pick_random(M.item_defs)
  elseif math.random() < 0.01 then
    char = M.pick_random(M.enemy_defs)
  end
  return char
end

M.get_thing = function(char)
  return M.item_defs[char] or M.enemy_defs[char] or M.terrain_defs[char]
end

M.to_pos = function(char)
  local enemy = M.enemy_defs[char]
  if enemy then
    return M.new_enemy(enemy)
  end
  local thing = M.get_thing(char)
  local block_vision = false
  if thing then
    block_vision = thing.block_vision
  end
  return {
    char = char,
    visible = true,
    block_vision = block_vision,
  }
end

M.new_enemy = function(enemy_def, row, col)
  local enemy = {}
  for k, v in pairs(enemy_def) do
    enemy[k] = v
  end
  enemy.row = row
  enemy.col = col
  enemy.hit_highlight = nil
  enemy.visible = true
  return enemy
end

return M
