--- all the interactions with the buffer that backs the map
---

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
  AutoCmdGroup = "NeoHackGameTick",
}

local defs = require("neohack.defs")
local state = require("neohack.state")
local message = require("neohack.message")

local namespace = vim.api.nvim_create_namespace("NeoHack")
local group = vim.api.nvim_create_augroup(M.AutoCmdGroup, { clear = true })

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
  local bufnr = lines and M.new_buffer(lines) or M.copy_buffer()
  M.buffers[bufnr] = init_buffer(bufnr, handlers)
  table.insert(M.levels, bufnr)
  M.buffers[bufnr].level = #M.levels
  M.read_buf(bufnr)
  return bufnr, #M.levels
end

--- Copy the current buffer and return the new buffer number
---@return integer bufnr
M.copy_buffer = function()
  local current_bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(current_bufnr, 0, -1, false)
  return M.new_buffer(lines)
end

---comment
---@param lines string[]
---@return integer
M.new_buffer = function(lines)
  local new_bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_lines(new_bufnr, 0, -1, false, lines)
  vim.api.nvim_set_current_buf(new_bufnr)
  return new_bufnr
end

M.setup_buffer = function(bufnr, first_floor)
  vim.api.nvim_set_current_buf(bufnr)
  if first_floor then
    M.set_cursor(first_floor.row, first_floor.col)
  end
  M.add_handlers(bufnr)
  M.setup_game_buffer(bufnr)
end

M.end_game = function()
  for bufnr, _ in pairs(M.buffers) do
    print("end game " .. bufnr)
    -- M.handle_moved = nil
    -- M.handle_insert = nil
    -- M.handle_changed = nil
    -- M.handle_yanked = nil
    M.remove_handlers(bufnr)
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
    M.add_moved_handlers(bufnr)
    M.add_insert_handlers(bufnr)
    M.add_change_handlers(bufnr)
    M.add_yank_handlers(bufnr)
  else
    error("missing handlers")
  end
end

--- Remove handlers for a specific buffer
---@param bufnr integer
M.remove_handlers = function(bufnr)
  vim.api.nvim_clear_autocmds({ group = M.AutoCmdGroup, buffer = bufnr })
end

--- Add moved handlers for a specific buffer
---@param bufnr integer
M.add_moved_handlers = function(bufnr)
  vim.api.nvim_create_autocmd("CursorMoved", {
    group = group,
    buffer = bufnr,
    callback = function()
      -- M.remove_handlers(bufnr)
      M.buffers[bufnr].handle_moved()
      -- M.add_handlers(bufnr)
    end,
  })
end

--- Add insert handlers for a specific buffer
---@param bufnr integer
M.add_insert_handlers = function(bufnr)
  -- vim.api.nvim_create_autocmd("InsertCharPre", {
  vim.api.nvim_create_autocmd("TextChangedI", {
    group = group,
    buffer = bufnr,
    callback = function()
      M.buffers[bufnr].handle_insert()
      -- vim.schedule(function()
      --   M.write_buf(bufnr)
      -- end)
    end,
  })

  vim.api.nvim_create_autocmd("InsertEnter", {
    group = group,
    buffer = bufnr,
    callback = function()
      M.buffers[bufnr].handle_insert_enter()
      -- vim.schedule(function()
      --   M.write_buf(bufnr)
      -- end)
    end,
  })
end

---TODO: deprecated cursor moved also handles changed
--- Add change handlers for a specific buffer
---@param bufnr integer
M.add_change_handlers = function(bufnr)
  vim.api.nvim_create_autocmd("TextChanged", {
    group = group,
    buffer = bufnr,
    callback = function()
      -- M.remove_handlers(bufnr)
      ---TODO: deprecated cursor moved also handles changed
      -- M.buffers[bufnr].handle_changed()
      -- M.add_handlers(bufnr)
    end,
  })
end

--- Add yank handlers for a specific buffer
---@param bufnr integer
M.add_yank_handlers = function(bufnr)
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = group,
    buffer = bufnr,
    callback = function()
      -- M.remove_handlers(bufnr)
      M.buffers[bufnr].handle_yanked()
      -- M.add_handlers(bufnr)
    end,
  })
end

--- Apply the callback to move to the next frame for a specific buffer
---@param callback function()
M.tick = function(callback)
  callback()
  M.write_buf(nil)
end

--TODO: is this actually used now that maps are generated? it creates entities from the existing chars
--- Read buffer content and update the cells for a specific buffer
---@param bufnr integer
---@return Entity[][]
M.read_a_buf = function(bufnr)
  local new_cells = {} -- prepare a new frame
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for row, value in ipairs(lines) do
    local result = {}
    for col = 1, #value do
      local char = value:sub(col, col)
      result[col] = defs.new_entity_from_char(char, row, col)
    end
    new_cells[row] = result
  end
  return new_cells
end

--- Read buffer content as a grid of chars
---@param bufnr integer
---@return string[][]
M.read_buf_chars = function(bufnr)
  local new_cells = {} -- prepare a new frame
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for row, value in ipairs(lines) do
    local result = {}
    for col = 1, #value do
      local char = value:sub(col, col)
      result[col] = char
    end
    new_cells[row] = result
  end
  return new_cells
end

--- Read buffer content and update the cells for a specific buffer
---@param bufnr integer
M.read_buf = function(bufnr)
  -- replace the old frame
  M.buffers[bufnr].cells = M.read_a_buf(bufnr)
end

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

  local lines = {}
  for row_index, row in ipairs(M.buffers[bufnr].cells) do
    local value = {}
    for _, col in ipairs(row) do
      if col.visible then
        table.insert(value, col.char)
      elseif col.seen then
        table.insert(value, col.char)
      else
        table.insert(value, defs.not_visible)
      end
    end
    lines[row_index] = table.concat(value)
  end
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
end

--- Get the entity at a specific position in a specific buffer
---@param row integer
---@param col integer
---@return Entity?
M.get_entity_at_pos = function(row, col)
  local bufnr = state.current_bufnr
  local line = M.buffers[bufnr].cells[row]
  if not line then
    return nil
  end
  local entity = line[col]
  if entity then
    if entity.row ~= row or entity.col ~= col then
      message.notify(
        "entity mismatch " .. entity.char .. " " .. entity.row .. " " .. entity.col .. " " .. row .. " " .. col
      )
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
  local bufnr = state.current_bufnr
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  local entity = M.buffers[bufnr].cells[row][col]
  -- message.notify("under cursor " .. row .. " " .. col .. " " .. entity.char)
  return row, col, entity
end

--- Replace the entity at a specific position in a specific buffer
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param entity Entity
M.set_entity_at_cell = function(row, col, entity)
  local bufnr = state.current_bufnr
  entity.row = row
  entity.col = col
  M.buffers[bufnr].cells[row][col] = entity
end

--- Insert an entity at a specific position in a specific buffer
---@param row integer
---@param col integer
---@param entity Entity
M.insert_entity_at_cell = function(row, col, entity)
  local bufnr = state.current_bufnr
  entity.row = row
  entity.col = col
  table.insert(M.buffers[bufnr].cells[row], col, entity)
  -- increment the remaining cols in the row
  for i = col + 1, #M.buffers[bufnr].cells[row] do
    M.buffers[bufnr].cells[row][i].col = i
  end
end

--- Set highlight for a specific position in a specific buffer
---@param row integer
---@param col integer
---@param highlight string?
M.set_highlight = function(row, col, highlight)
  local bufnr = state.current_bufnr
  if not bufnr then
    error("no bufnr")
  end
  if highlight then
    vim.defer_fn(function()
      vim.api.nvim_buf_add_highlight(bufnr, namespace, highlight, row - 1, col - 1, col)
    end, 1)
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

--- Highlight hit at a specific position in a specific buffer
---@param row integer
---@param col integer
---@param highlight string
---@param timeout integer
M.highlight_hit = function(row, col, highlight, timeout)
  local bufnr = state.current_bufnr
  if not bufnr then
    error("no bufnr")
  end
  M.set_highlight(row, col, highlight)
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(bufnr, namespace, row - 1, row)
  end, timeout)
end

---comment
---@param row integer
---@param col integer
M.set_cursor = function(row, col)
  vim.api.nvim_win_set_cursor(0, { row, col - 1 })
end

---comment
M.move_prev_cursor = function()
  -- TODO: show the bouncing effect using smear-cursor
  -- vim.defer_fn(function()
  M.set_cursor(state.prev_cursor.row, state.prev_cursor.col)
  -- end, 10)
end

-- TODO: do we need to save/restore buffer settings anymore with a copy of the buffer?
---comment
---@return integer bufnr
M.setup_game_buffer = function(bufnr)
  local winnr = 0
  if not bufnr then
    error("No buffer found")
  end
  M.buffers[bufnr].buf_settings = {
    spell = vim.wo[winnr].spell,
    hlsearch = vim.api.nvim_get_option("hlsearch"),
    wrap = vim.wo[winnr].wrap,
    listchars = vim.o.listchars,
    cursorline_hl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false }),
    cursorcolumn_hl = vim.api.nvim_get_hl(0, { name = "CursorColumn", link = false }),
    statusline = vim.o.statusline,
    laststatus = vim.o.laststatus,
  }

  vim.api.nvim_buf_clear_namespace(bufnr, -1, 0, -1)

  vim.api.nvim_buf_set_option(bufnr, "cursorline", true)
  vim.api.nvim_buf_set_option(bufnr, "cursorcolumn", true)

  vim.api.nvim_buf_set_option(bufnr, "spell", false)
  vim.cmd.nohlsearch()
  vim.cmd("set nowrap")
  vim.o.listchars = ""

  -- set the statusline to show in game info
  vim.o.statusline = "%!v:lua.require'neohack'.status_line()"
  vim.o.laststatus = 3

  -- TODO: disable code complete

  return bufnr
end

---comment
M.restore_original_settings = function(bufnr)
  if not bufnr then
    error("No buffer found")
  end
  vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)

  local buf = M.buffers[bufnr]
  if buf.buf_settings then
    ---@diagnostic disable-next-line: undefined-field
    vim.api.nvim_buf_set_option(bufnr, "spell", buf.buf_settings.spell)
    ---@diagnostic disable-next-line: undefined-field
    if buf.buf_settings.spell then
      vim.cmd("set spell")
    end
    ---@diagnostic disable-next-line: undefined-field
    if buf.buf_settings.hlsearch then
      vim.cmd("set hlsearch")
    end
    ---@diagnostic disable-next-line: undefined-field
    if buf.buf_settings.wrap then
      vim.cmd("set wrap")
    end
    ---@diagnostic disable-next-line: undefined-field
    vim.o.listchars = buf.buf_settings.listchars
    vim.o.statusline = buf.buf_settings.status_line
    vim.o.laststatus = buf.buf_settings.laststatus
  end
end

return M
