--- all the interactions with the buffer that backs the map
---

local view_buffer = require("neohack.view_buffer")
local Def = require("neohack.def")
local animate = require("neohack.animate")

---@class Buffer
--- @field bufnr integer
--- @field level integer
--- @field cells Entity[][]
--- @field buf_settings table
--- @field handle_moved function
--- @field handle_insert function
--- @field handle_insert_enter function
--- @field handle_changed function
--- @field handle_yanked function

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

--- Initialize buffer-specific data
local function init_buffer(bufnr, handlers)
  return {
    bufnr = bufnr,
    level = 0,
    cells = {},
    buf_settings = nil,
    handle_moved = handlers.handle_moved,
    handle_insert = handlers.handle_insert,
    handle_insert_enter = handlers.handle_insert_enter,
    handle_changed = handlers.handle_changed,
    handle_yanked = handlers.handle_yanked,
  }
end

M.create_new_buffer = function(lines, handlers)
  local bufnr = lines and view_buffer.new_buffer(lines) or view_buffer.copy_buffer()
  M.buffers[bufnr] = init_buffer(bufnr, handlers)
  table.insert(M.levels, bufnr)
  M.buffers[bufnr].level = #M.levels
  -- M.read_buf(bufnr)
  return bufnr, #M.levels
end

M.setup_buffer = function(bufnr, first_floor)
  view_buffer.setup_buffer(bufnr, first_floor)
  M.add_handlers(bufnr)
  M.setup_game_buffer(bufnr)
end

M.setup_game_buffer = function(bufnr)
  view_buffer.setup_game_buffer(bufnr, M.buffers[bufnr])
end

M.restore_original_settings = function(bufnr)
  view_buffer.restore_original_settings(bufnr, M.buffers[bufnr])
end

M.end_game = function()
  for bufnr, _ in pairs(M.buffers) do
    print("end game " .. bufnr)
    -- M.handle_moved = nil
    -- M.handle_insert = nil
    -- M.handle_changed = nil
    -- M.handle_yanked = nil
    view_buffer.remove_handlers(bufnr)
    M.restore_original_settings(bufnr)
  end
end

--- Add handlers for a specific buffer
---@param bufnr integer
M.add_handlers = function(bufnr)
  local buf_data = M.buffers[bufnr]
  if
    buf_data.handle_moved
    and buf_data.handle_insert
    and buf_data.handle_insert_enter
    and buf_data.handle_changed
    and buf_data.handle_yanked
  then
    view_buffer.add_handler(buf_data, "CursorMoved", buf_data.handle_moved)
    view_buffer.add_handler(buf_data, "TextChangedI", buf_data.handle_insert)
    view_buffer.add_handler(buf_data, "InsertEnter", buf_data.handle_insert_enter)
    -- changed is part of CursorMoved now
    -- view_buffer.add_handler(buf_data, "TextChanged", buf_data.handle_changed)
    view_buffer.add_handler(buf_data, "TextYankPost", buf_data.handle_yanked)
  else
    error("missing handlers")
  end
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
  view_buffer.write_buf(bufnr, M.buffers[bufnr].cells)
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
    vim.defer_fn(function()
      -- message.debug("animating false")
      state.animating = false
      --TODO: what should this timer be?

      -- ensure player always bounces off after animations
      local _, _, entity = M.get_under_cursor()
      if entity.type ~= Def.DefType.floor and entity.type ~= Def.DefType.item then
        -- vim.defer_fn(function()
        state.player:restore_previous_position()
      -- end, 50)
      else
        state.player:store_previous_position()
      end
    end, 10)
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
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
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

--- Highlight cursor line and column with specific settings
---@param highlight table
M.highlight_cursor = function(highlight)
  local bufnr = state.current_bufnr
  vim.api.nvim_set_hl(0, "CursorLine", highlight)
  vim.api.nvim_set_hl(0, "CursorColumn", highlight)

  vim.defer_fn(function()
    vim.api.nvim_set_hl(0, "CursorLine", M.buffers[bufnr].buf_settings.cursorline_hl)
    vim.api.nvim_set_hl(0, "CursorColumn", M.buffers[bufnr].buf_settings.cursorcolumn_hl)
  end, 50)
end

return M
