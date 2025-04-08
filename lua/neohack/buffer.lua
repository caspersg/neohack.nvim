--- all the interactions with the buffer that backs the map
---

local view_buffer = require("neohack.view_buffer")
local Def = require("neohack.def")
local animate = require("neohack.animate")
local constant_defs = require("neohack.constant_defs")

---@class Buffer
--- @field bufnr integer
--- @field level integer
--- @field cells Entity[][]
--- @field buf_settings table

local M = {
  --- bufnr to buffer
  ---@type table<integer, Buffer>
  buffers = {},
  --- level to bufnr
  ---@type table<integer, integer>
  levels = {},
}

local state = require("neohack.state")
local message = require("neohack.message")
local api = require("neohack.api")

--- Initialize buffer-specific data
---@param bufnr integer
---@return Buffer
local function init_buffer(bufnr)
  return {
    bufnr = bufnr,
    level = 0,
    cells = {},
    buf_settings = nil,
  }
end

M.setup_new_buffer = function(bufnr)
  M.buffers[bufnr] = init_buffer(bufnr)
  table.insert(M.levels, bufnr)
  M.buffers[bufnr].level = #M.levels
  -- M.read_buf(bufnr)
  return #M.levels
end

-- --- Read buffer content and update the cells for a specific buffer
-- ---@param bufnr integer
-- M.read_buf = function(bufnr)
--   -- replace the old frame
--   M.buffers[bufnr].cells = view_buffer.read_a_buf(bufnr)
-- end

--- Write the buffer content based on the cells for a specific buffer
---comment
---@param bufnr integer | nil
M.write_buf = function(bufnr)
  if not bufnr then
    bufnr = state.current_bufnr
    if not bufnr then
      error("no bufnr")
    end
  end
  api.render.write_buf(bufnr, M.cells_to_render(M.buffers[bufnr].cells))
end

--- Write the buffer content based on the cells for a specific buffer
---comment
---@param cells Entity[][]
---@return string[]
M.cells_to_render = function(cells)
  local lines = {}
  for row_index, row in ipairs(cells) do
    local value = {}
    for _, entity in ipairs(row) do
      if entity.movement.visible then
        if not state.player.vision:can_see(entity) then
          if state.debug then
            table.insert(value, "^")
          else
            table.insert(value, " ")
          end
        else
          table.insert(value, entity.movement.char)
        end
      elseif entity.movement.seen then
        table.insert(value, entity.movement.char)
      else
        table.insert(value, constant_defs.not_visible)
      end
    end
    lines[row_index] = table.concat(value)
  end
  return lines
end

--- Apply the callback to move to the next frame for a specific buffer
---@param callback function()
M.tick = function(callback)
  if state.animating then
    message.debug("animating so skip tick")
    return
  end
  callback()
  M.write_buf(nil)
  M.animations()
end

M.animations = function()
  -- message.debug("animating true")
  state.animating = true
  animate.show_animations(M.get_entity_at_pos, function()
    vim.schedule(function()
      -- message.debug("animating false")
      state.animating = false

      state.player:handle_bounce()
      --TODO: what should this timer be?
    end)
  end)
end

--- Get the entity at a specific position in a specific buffer, including player
---@param row integer
---@param col integer
---@param skip_player boolean?
---@return Entity
M.get_entity_at_pos = function(row, col, skip_player)
  if not skip_player then
    if state.player.movement.row == row and state.player.movement.col == col then
      return state.player
    end
  end
  local bufnr = state.current_bufnr
  local line = M.buffers[bufnr].cells[row]
  if not line then
    -- TODO: is this an actual error?
    -- message.notify("no line at " .. row)
    ---@diagnostic disable-next-line: return-type-mismatch
    return nil
  end
  local entity = line[col]
  if entity then
    if entity.movement.row ~= row or entity.movement.col ~= col then
      message.notify("entity mismatch", entity.movement.char, entity.movement.row, entity.movement.col, row, col)
    end
  else
    -- message.notify("nothing at " .. row .. " " .. col)
  end
  return entity
end

--- Get cursor position and the entity under the cursor in a specific buffer
---@return integer -- row 1 indexed
---@return integer -- col 1 indexed
---@return Entity
M.get_under_cursor = function()
  local row, col = api.cursor.get()
  col = col + 1
  local entity = M.get_entity_at_pos(row, col, true)
  -- message.notify("under cursor " .. row .. " " .. col .. " " .. entity.movement.char)
  return row, col, entity
end

--- Replace the entity at a specific position in a specific buffer
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param entity Entity
M.set_entity_at_cell = function(row, col, entity)
  local bufnr = state.current_bufnr
  entity.movement.row = row
  entity.movement.col = col
  -- TODO: deal with nil
  local buf = M.buffers[bufnr]
  if not buf then
    error("no buffer")
  end
  -- don't set the player char
  if entity.type ~= Def.DefType.player then
    -- error("set entity at " .. row .. " " .. col)
    -- message.notify(vim.inspect(buf.cells[row][col]))
    buf.cells[row][col] = entity
  end
end

--- Insert an entity at a specific position in a specific buffer
---@param row integer
---@param col integer
---@param entity Entity
M.insert_entity_at_cell = function(row, col, entity)
  local bufnr = state.current_bufnr
  entity.movement.row = row
  entity.movement.col = col
  table.insert(M.buffers[bufnr].cells[row], col, entity)
  -- increment the remaining cols in the row
  for i = col + 1, #M.buffers[bufnr].cells[row] do
    M.buffers[bufnr].cells[row][i].movement.col = i
  end
end

return M
