--- ability to move, and visibility
---

local moves = require("neohack.moves")
local Move = require("neohack.move")
local buffer = require("neohack.buffer")
local constant_defs = require("neohack.constant_defs")
local view_buffer = require("neohack.view_buffer")
local utils = require("neohack.utils")
local state = require("neohack.state")
local Def = require("neohack.def")
local message = require("neohack.message")

---@class Movement
---@field parent Entity
---@field char string
---@field moves Move[]|nil
---@field row integer
---@field col integer
---@field visible boolean
---@field seen boolean
local Movement = {}
Movement.__index = Movement
Movement.__name = "Movement"

---comment
---@param parent Entity
---@param char string
---@param moves_set Move[]
---@param row integer
---@param col integer
---@param block_vision boolean
---@return Movement
function Movement.new(parent, char, moves_set, row, col, block_vision)
  local instance = {
    parent = parent,

    --TODO: should these be attributes?
    char = char,
    moves = moves_set,
    --TODO: if these were attributes, spells could affect position
    row = row,
    col = col,

    --TODO: could these be attributes?
    visible = true,
    seen = false,
  }
  parent.attributes.scared = 0.01
  --TODO: make this a number
  parent.attributes.block_vision = block_vision
  setmetatable(instance, Movement)
  return instance
end

function Movement:inspect()
  return "char=" .. self.char .. " row=" .. self.row .. " col=" .. self.col
end
function Movement:attributes()
  return {
    char = self.char,
    moves = self.moves,
    row = self.row,
    col = self.col,
    visible = self.visible,
    seen = self.seen,
    scared = self.parent.attributes.scared,
    block_vision = self.parent.attributes.block_vision,
  }
end

---comment
---@param row integer
---@param col integer
---@return Move[] sorted moves sorted by closest, moves are still relative
function Movement:moves_by_distance(row, col)
  ---@type Move[]
  local moves_with_distances = {}
  for _, move in pairs(self.moves or moves.eight) do
    local distance = move.manhattan_distance(self.row + move.row, self.col + move.col, row, col)
    table.insert(moves_with_distances, Move.new({ dir = move.dir, row = move.row, col = move.col, dist = distance }))
  end
  table.sort(moves_with_distances, function(a, b)
    return a.dist < b.dist
  end)
  return moves_with_distances
end

---comment
---@param move Move
function Movement:make_move(move)
  local new_row, new_col = self.row + move.row, self.col + move.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  local player_row, player_col = state.player.movement.row, state.player.movement.col
  local on_player = new_row == player_row and new_col == player_col
  local is_floor = entity and entity.movement.char == constant_defs.floor_char
  if is_floor and not on_player and new_row > 0 and new_col > 0 then
    -- message.notify("making move " .. vim.inspect(self) .. " " .. vim.inspect(move))
    buffer.set_entity_at_cell(self.row, self.col, state.entity_generator.new_floor(self.row, self.col))
    view_buffer.set_highlight(self.row, self.col, nil)

    buffer.set_entity_at_cell(new_row, new_col, self.parent)
    -- TODO: without this it leaves a hit to the enemy location
    if self.visible then
      view_buffer.set_highlight(new_row, new_col, constant_defs.enemy_highlight)
    end
    return true
  else
    -- message.notify("can't move to " .. char or "" .. " " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    return false
  end
end

---comment
---@param try_move function
function Movement:move_closer_to_target(try_move)
  if self.parent.attributes.target then
    local target_row = self.parent.attributes.target.movement.row
    local target_col = self.parent.attributes.target.movement.col
    local move_list = self:moves_by_distance(target_row, target_col)

    -- run away from target if scared
    local in_fear = false
    if self.parent.attributes.scared > math.random() then
      move_list = utils.reverse_array(move_list)
      in_fear = true
    end

    -- message.notify("moves " .. vim.inspect(moves))
    -- makes the random move when targeting lower
    if (math.random() * 0.2) < self.parent.attributes.randomness then
      -- randomly do a random move
      -- message.notify("random move")
      self:make_move(self.moves[math.random(#self.moves)])
    else
      -- message.notify("move " .. mover.name .. vim.inspect(move_list))
      for _, move in ipairs(move_list) do
        if try_move(self, move, in_fear, target_row, target_col) then
          return
        end
      end
    end
  else
    -- move randomly if no target
    self:make_move(self.moves[math.random(#self.moves)])
  end
end

---comment
---@param move Move
---@param in_fear boolean
---@param target_row integer
---@param target_col integer
---@return boolean move successful
function Movement:enemy_try_move(move, in_fear, target_row, target_col)
  local new_row = self.row + move.row
  local new_col = self.col + move.col
  local player_row, player_col = state.player.movement.row, state.player.movement.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  -- message.notify( "move " .. mover.name .. " to 'nil' " .. vim.inspect(move) .. " dist: " .. move.dist .. " r:" .. self.row + move.row .. " c:" .. self.col + move.col)
  if entity then
    -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
    -- invincible for a couple of moves
    if new_row == player_row and new_col == player_col then
      if state.turn_counter < 2 then
        state.player.combat:dodge(self.parent.combat)
      else
        -- hit player
        state.player:hit_by(self.parent, target_row, target_col)
      end
      return true
    elseif
      entity
      --TODO: make enemy factions to generalize friend vs enemy
      and entity.type == Def.DefType.friend -- attack friends
      and entity.type == Def.DefType.enemy -- attack other enemies
    then
      -- mover.combat:entity_attack_entity(mover, entity)
      self.parent.combat:attack(entity.combat)
    else
      self:make_move(move)
      if in_fear then
        message.notify(self.parent.name .. " is scared")
      end
      return true
    end
  end
  return false
end

---comment
---@param move Move
---@param in_fear boolean
---@param target_row integer
---@param target_col integer
---@return boolean move successful
function Movement:friend_try_move(move, in_fear, target_row, target_col)
  local new_row = self.row + move.row
  local new_col = self.col + move.col
  local player_row, player_col = state.player.movement.row, state.player.movement.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)
  -- message.notify( "move " .. mover.name .. " to 'nil' " .. vim.inspect(move) .. " dist: " .. move.dist .. " r:" .. self.row + move.row .. " c:" .. self.col + move.col)
  if entity then
    -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
    -- invincible for a couple of moves
    if new_row == player_row and new_col == player_col then
      state.player.attributes.health = state.player.attributes.health + 0.5
      message.notify(self.parent.name .. " Hugged you")
    elseif entity and entity.type == Def.DefType.enemy then
      -- mover.combat:entity_attack_entity(mover, entity)
      self.parent.combat:attack(entity.combat)
    else
      self:make_move(move)
      if in_fear then
        message.notify(self.parent.name .. " is scared")
      end
      return true
    end
  end
  return false
end

---comment
---@param direction string hjkl
function Movement:kick(direction)
  local move = Move.directions[direction]
  if move == nil then
    return
  end
  local player_row, player_col = buffer.get_under_cursor()
  local kick_row, kick_col = player_row + move.row, player_col + move.col
  local target = buffer.get_entity_at_pos(kick_row, kick_col)
  if target then
    if target.movement:make_move(move) then
      message.notify("Kicked " .. target.name)
    else
      message.notify("Kick failed on " .. target.name)
    end
  else
    message.notify("Kicked the air")
  end
end

return Movement
