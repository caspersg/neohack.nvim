local state = require("neohack.state")
local Def = require("neohack.def")
local buffer = require("neohack.buffer")
-- local Health = require("neohack.components.health")
-- local Inventory = require("neohack.components.inventory")
-- local Combat = require("neohack.components.combat")
-- local Sneak = require("neohack.components.sneak")
-- local Fuse = require("neohack.components.fuse")
-- local Vision = require("neohack.components.vision")
-- local Eat = require("neohack.components.eat")
-- local Movement = require("neohack.components.movement")
-- local moves = require("neohack.moves")
local generated_defs = require("neohack.generated_defs")
local Entity = require("neohack.entity")
local Player = require("neohack.player")
local api = require("neohack.api")
local vim_render = require("neohack.vim.render")

local M = {}

M.word_list = {
  a = { "abc" },
  b = { "abc" },
  c = { "abc" },
  d = { "abc" },
  e = { "abc" },
  f = { "abc" },
  g = { "abc" },
  h = { "abc" },
  i = { "abc" },
  j = { "abc" },
  k = { "abc" },
  l = { "abc" },
  m = { "abc" },
  n = { "abc" },
  o = { "abc" },
  p = { "abc" },
  q = { "abc" },
  r = { "abc" },
  s = { "abc" },
  t = { "abc" },
  u = { "abc" },
  v = { "abc" },
  w = { "abc" },
  x = { "abc" },
  y = { "abc" },
  z = { "abc" },
}

M.setup_game = function()
  api.notify = print
  api.debug = print
  api.render = vim_render
  state.current_level = 1
  ---@diagnostic disable-next-line: missing-fields
  buffer.buffers[1] = {
    cells = { {
      {},
    }, {
      {},
    } },
  }
  generated_defs.enemy_list = M.word_list
  generated_defs.item_list = M.word_list

  state.player = Player.new()
  state.player.movement.row = 1
  state.player.movement.col = 1
end

M.good_weapon = function()
  local w = M.new_entity("good_weapon")
  w.attributes.damage = 3
  w.attributes.hit_rate = 1.5
  w.attributes.durability = 10
  return w
end

M.bad_weapon = function()
  local w = M.new_entity("bad_weapon")
  w.attributes.damage = 3
  w.attributes.hit_rate = 0.01
  w.attributes.durability = 2
  return w
end

-- ---comment
-- ---@param name any
-- ---@return Entity
-- M.entity = function(name)
--   local it = {
--     name = name,
--   }
--   it.movement = Movement.new(it, name[1], moves.four, 1, 1, false)
--   it.inventory = Inventory.new(it)
--   it.health = Health.new(it, 10)
--   it.combat = Combat.new(it, 2, 4, 0.5, M.good_weapon)
--   it.sneak = Sneak.new(it)
--   it.fuse = Fuse.new(it)
--   it.eat = Eat.new(it)
--   it.vision = Vision.new(it, 0.5)
--   return it
-- end

---comment
---@return Entity
M.new_entity = function(name)
  local def = {
    name = name,
    type = "enemy",
    char = "o",
    moves = nil,
    block_vision = false,
    health = 10,
    damage = 1,
    durability = 10,
    hit_rate = 0.5,
    vision = 0.5,
    randomness = 0.1,
    view_distance = 10,
  }
  return Entity.new(def, 1, 1)
end

M.level = 1

---comment
---@param chars string[][]
M.set_buffer = function(chars)
  state.current_level = M.level
  ---@diagnostic disable-next-line: missing-fields
  buffer.buffers[M.level] = {
    cells = M.toEntities(chars),
  }
end

---comment
---@param chars string[][]
---@return Entity[][]
M.toEntities = function(chars)
  local entities = {}
  for i, row in ipairs(chars) do
    local entity_row = {}
    for j, char in ipairs(row) do
      table.insert(entity_row, M.newE(char, i, j))
    end
    table.insert(entities, entity_row)
  end
  return entities
end

M.enemy = "E"
M.friend = "F"

---comment
---@param name string
---@return Entity
M.newE = function(name, row, col)
  local type = Def.DefType.item
  if name == M.enemy or name == "x" then
    type = Def.DefType.enemy
  elseif name == M.friend then
    type = Def.DefType.friend
  elseif name == " " then
    type = Def.DefType.floor
  elseif name == "P" then
    type = Def.DefType.player
  end
  ---@diagnostic disable-next-line: missing-fields
  return Entity.new({
    char = name,
    name = "entity " .. name,
    type = type,
    block_vision = true,
  }, row, col)
end

return M
