--- ability to move, and visibility
---

local moves = require("neohack.moves")
local Move = require("neohack.move")
local buffer = require("neohack.buffer")
local constant_defs = require("neohack.constant_defs")
local view_buffer = require("neohack.view_buffer")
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
    -- char = self.char,
    moves = self.moves,
    -- row = self.row,
    -- col = self.col,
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
  local on_player = entity and entity.type == Def.DefType.player
  local is_floor = entity and entity.movement.char == constant_defs.floor_char
  if is_floor and not on_player and new_row > 0 and new_col > 0 then
    self:move_to(new_row, new_col)
    return true
  else
    -- message.notify("can't move to " .. char or "" .. " " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    return false
  end
end

---@param row integer
---@param col integer
function Movement:move_to(row, col)
  -- message.notify("making move " .. vim.inspect(self) .. " " .. vim.inspect(move))
  -- don't delete item under player
  if self.parent.type ~= Def.DefType.player then
    buffer.set_entity_at_cell(self.row, self.col, state.entity_generator.new_floor(self.row, self.col))
    view_buffer.set_highlight(self.row, self.col, nil)
  else
    -- buffer.highlight_cursor(constant_defs.cursor_hit_highlight)
  end
  buffer.set_entity_at_cell(row, col, self.parent)
end

---comment
function Movement:move_closer_to_target()
  if self.parent.attributes.target then
    local target_row = self.parent.attributes.target.movement.row
    local target_col = self.parent.attributes.target.movement.col
    local move_list = self:moves_by_distance(target_row, target_col)

    -- run away from target if scared
    -- TODO: add back
    -- local in_fear = false
    -- if self.parent.attributes.scared > math.random() then
    --   move_list = utils.reverse_array(move_list)
    --   in_fear = true
    -- end
    local in_fear = false

    -- message.notify("moves " .. vim.inspect(moves))
    -- makes the random move when targeting lower
    if (math.random() * 0.2) < self.parent.attributes.randomness then
      -- randomly do a random move
      -- message.notify("random move")
      return self:make_move(self.moves[math.random(#self.moves)])
    else
      -- message.notify("move " .. mover.name .. vim.inspect(move_list))
      for _, move in ipairs(move_list) do
        if self:try_move(move, in_fear) then
          return true
        end
      end
    end
  else
    -- move randomly if no target
    return self:make_move(self.moves[math.random(#self.moves)])
  end
end

function Movement:sneak_move_closer_to_target()
  if self.parent.attributes.target then
    self.parent.sneak.sneaking = self.parent.sneak:try_sneak(self.parent.attributes.target.sneak)
    if self.parent.sneak.sneaking then
      message.debug(self.parent.name, "sneaking")
    end
  end
  return self:move_closer_to_target()
end

---comment
---@param move Move
---@param in_fear boolean
---@return boolean move successful
function Movement:try_move(move, in_fear)
  local new_row = self.row + move.row
  local new_col = self.col + move.col
  local entity = buffer.get_entity_at_pos(new_row, new_col)

  if entity == nil then
    return false
  end

  local type = self.parent.decision:target_type(entity)
  if type == Def.DefType.enemy then
    if entity.type == Def.DefType.player then
      if state.turn_counter < 2 then
        -- player is invincible for a couple of moves
        state.player.combat:dodge(self.parent.combat)
      else
        -- hit player
        state.player:hit_by(self.parent)
      end
      return true
    else
      -- mover.combat:entity_attack_entity(mover, entity)
      self.parent.combat:attack(entity.combat)
    end
  elseif type == Def.DefType.friend then
    entity.attributes.health = entity.attributes.health + 0.5
    message.notify(self.parent.name, "hugged", entity.name)
  else
    if type == Def.DefType.item then
      -- if cell has an item, pick it up
      if self.parent.inventory:npc_pickup_off_floor(entity) then
        return true
      end
    end
    self:make_move(move)
    if in_fear then
      message.notify(self.parent.name .. " is scared")
    end
    return true
  end
  return false
end

---comment
---@param direction string hjkl
---@return boolean if kick was attempted
function Movement:kick(direction)
  local move = Move.directions[direction]
  if move == nil then
    return false
  end
  local row, col = self.parent.movement.row, self.parent.movement.col
  local kick_row, kick_col = row + move.row, col + move.col
  local target = buffer.get_entity_at_pos(kick_row, kick_col)
  if target and target.type ~= Def.DefType.floor then
    if target.movement:make_move(move) then
      message.notify(self.parent.name, "kicked", target.name)
    else
      message.notify(self.parent.name, "kick failed on", target.name)
    end
    return true
  else
    return false
  end
end

---comment
---@param row integer
---@param col integer
---@param callback fun(int,int):boolean
local function local_cells(row, col, callback)
  -- try current pos first
  local order = { 0, -1, 1 }
  for _, delta_row in ipairs(order) do
    for _, delta_col in ipairs(order) do
      if callback(row + delta_row, col + delta_col) then
        return
      end
    end
  end
end

---comment
---@param skip_player boolean true if player counts as floor
---@return Entity?
function Movement:find_floor(skip_player)
  local floor = nil
  local_cells(self.parent.movement.row, self.parent.movement.col, function(row, col)
    local entity = buffer.get_entity_at_pos(row, col, skip_player)
    if entity and entity.type == Def.DefType.floor then
      floor = entity
      return true
    end
    return false
  end)
  return floor
end

return Movement
