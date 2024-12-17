--- all the interactions with the buffer that backs the map
---

---@class Buffer
--- -- @field lines table<integer, table<integer, Entity>>
---@field cells Entity[][]
local M = {
  bufnr = nil,
  cells = {},
  buf_settings = nil,
  handle_moved = nil,
  handle_insert = nil,
  handle_changed = nil,
  handle_yanked = nil,
  AutoCmdGroup = "NeoHackGameTick",
}

local defs = require("neohack.defs")
local state = require("neohack.state")
local namespace = vim.api.nvim_create_namespace("NeoHack")
local group = vim.api.nvim_create_augroup(M.AutoCmdGroup, { clear = true })

---comment
M.add_handlers = function()
  if M.handle_moved and M.handle_insert and M.handle_changed and M.handle_yanked then
    M.add_moved_handlers()
    M.add_insert_handlers()
    M.add_change_handlers()
    M.add_yank_handlers()
  end
end

---comment
M.remove_handlers = function()
  vim.api.nvim_clear_autocmds({ group = M.AutoCmdGroup })
end

---comment
M.add_moved_handlers = function()
  vim.api.nvim_create_autocmd({
    "CursorMoved",
  }, {
    group = group,
    buffer = M.bufnr,
    callback = function()
      M.remove_handlers()
      M.handle_moved()
      M.add_handlers()
    end,
  })
end

---comment
M.add_insert_handlers = function()
  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = group,
    buffer = M.bufnr,
    callback = function()
      M.handle_insert()
      vim.schedule(function()
        M.write_buf()
      end)
    end,
  })
end

---comment
M.add_change_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextChanged",
  }, {
    group = group,
    buffer = M.bufnr,
    callback = function()
      M.remove_handlers()
      M.handle_changed()
      M.add_handlers()
      -- causes recursive calls
      -- vim.schedule(function()
      --   M.write_buf()
      --   vim.schedule(function()
      --     M.add_handlers()
      --   end)
      -- end)
    end,
  })
end

---comment
M.add_yank_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextYankPost",
  }, {
    group = group,
    buffer = M.bufnr,
    callback = function()
      M.remove_handlers()
      M.handle_yanked()
      M.add_handlers()
    end,
  })
end

---comment
---@return integer bufnr
M.copy_buffer = function()
  local current_bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(current_bufnr, 0, -1, false)
  local new_bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_lines(new_bufnr, 0, -1, false, lines)
  vim.api.nvim_set_current_buf(new_bufnr)
  M.bufnr = new_bufnr
  return new_bufnr
end

---apply the callback to move to the next frame
---@param callback function()
M.tick = function(callback)
  -- can't read into buf, as it overwrites hidden state
  -- M.read_buf()

  callback()

  M.write_buf()
end

---comment
M.read_buf = function()
  local new_cells = {} -- prepare a new frame
  local lines = vim.api.nvim_buf_get_lines(M.bufnr, 0, -1, false)
  for row, value in ipairs(lines) do
    local result = {}
    for col = 1, #value do
      local char = value:sub(col, col)
      result[col] = defs.new_entity_from_char(char, row, col)
    end
    new_cells[row] = result
  end
  -- replace the old frame
  M.cells = new_cells
end

---comment
M.write_buf = function()
  local lines = {}
  for row_index, row in ipairs(M.cells) do
    local value = {}
    for _, col in ipairs(row) do
      if col.visible then
        table.insert(value, col.char)
      else
        table.insert(value, defs.not_visible)
      end
    end
    lines[row_index] = table.concat(value)
  end
  vim.api.nvim_buf_set_lines(M.bufnr, 0, -1, false, lines)
end

---comment
---@param row integer
---@param col integer
---@return Entity?
M.get_entity_at_pos = function(row, col)
  local line = M.cells[row]
  if not line then
    return nil
  end
  return line[col]
end

---get the character at a position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return string? single char
M.get_char_at = function(row, col)
  -- TODO: do we need to return player here?
  local cursorRow, cursorCol = unpack(vim.api.nvim_win_get_cursor(0))
  cursorCol = cursorCol + 1
  if row == cursorRow and col == cursorCol then
    return defs.player
  else
    local thing = M.get_entity_at_pos(row, col)
    if not thing then
      return nil
    end
    return thing.char
  end
end

--- get cursor position and char under cursor
---@return integer -- row 1 indexed
---@return integer -- col 1 indexed
---@return Entity
M.get_under_cursor = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  -- TODO: deal with empty lines
  local entity = M.cells[row][col]
  -- message.notify("on " .. row .. " " .. col .. " " .. char_under_cursor)
  return row, col, entity
end

--- replace the entity at a position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param entity Entity the item or enemy or whatever
M.set_entity_at_cell = function(row, col, entity)
  entity.row = row
  entity.col = col
  M.cells[row][col] = entity
end

---comment
---@param row integer
---@param col integer
---@param entity Entity
M.insert_entity_at_cell = function(row, col, entity)
  entity.row = row
  entity.col = col
  table.insert(M.cells[row], col, entity)
  -- increment the remaining cols in the row
  for i = col + 1, #M.cells[row] do
    M.cells[row][i].col = i
  end
end

---comment
---@param row integer
---@param col integer
---@param highlight string?
M.set_highlight = function(row, col, highlight)
  if highlight then
    vim.defer_fn(function()
      -- message.notify("hi " .. row .. " " .. col)
      vim.api.nvim_buf_add_highlight(M.bufnr, namespace, highlight, row - 1, col - 1, col)
    end, 1)
  end
end

---comment
---@param highlight table
M.highlight_cursor = function(highlight)
  vim.api.nvim_set_hl(0, "CursorLine", highlight)
  vim.api.nvim_set_hl(0, "CursorColumn", highlight)

  vim.defer_fn(function()
    ---@diagnostic disable-next-line: undefined-field
    vim.api.nvim_set_hl(0, "CursorLine", M.buf_settings.cursorline_hl)
    ---@diagnostic disable-next-line: undefined-field
    vim.api.nvim_set_hl(0, "CursorColumn", M.buf_settings.cursorcolumn_hl)
  end, 50)
end

---comment
---@param row integer
---@param col integer
---@param highlight string
---@param timeout integer
M.highlight_hit = function(row, col, highlight, timeout)
  M.set_highlight(row, col, highlight)
  -- TODO: use custom highlight
  -- vim.api.nvim_buf_add_highlight(M.bufnr, namespace, "NeoHackHit", row, col-1, col)
  -- Remove the virtual text after 500ms
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(M.bufnr, namespace, row - 1, row)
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
M.setup_game_buffer = function()
  local bufnr = M.bufnr
  local winnr = 0
  if not bufnr then
    error("No buffer found")
  end
  M.buf_settings = {
    spell = vim.wo[winnr].spell,
    hlsearch = vim.api.nvim_get_option("hlsearch"),
    wrap = vim.wo[winnr].wrap,
    listchars = vim.o.listchars,
    cursorline_hl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false }),
    cursorcolumn_hl = vim.api.nvim_get_hl(0, { name = "CursorColumn", link = false }),
  }

  vim.api.nvim_buf_clear_namespace(bufnr, -1, 0, -1)

  vim.api.nvim_buf_set_option(bufnr, "cursorline", true)
  vim.api.nvim_buf_set_option(bufnr, "cursorcolumn", true)

  vim.api.nvim_buf_set_option(bufnr, "spell", false)
  vim.cmd.nohlsearch()
  vim.cmd("set nowrap")
  vim.o.listchars = ""
  -- TODO: disable code complete

  require("smear_cursor").setup({ cursor_color = "#178f11", normal_bg = "#282828" })
  -- require("smear_cursor").setup({ cursor_color = "#ff8800", stiffness = 0.9, trailing_stiffness = 0.1, trailing_exponent = 1, gamma = 1, volume_reduction_exponent = -0.1, })
  return bufnr
end

---comment
M.restore_original_settings = function()
  local bufnr = M.bufnr
  if not bufnr then
    error("No buffer found")
  end
  vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)

  if M.buf_settings then
    ---@diagnostic disable-next-line: undefined-field
    vim.api.nvim_buf_set_option(bufnr, "spell", M.buf_settings.spell)
    ---@diagnostic disable-next-line: undefined-field
    if M.buf_settings.spell then
      vim.cmd("set spell")
    end
    ---@diagnostic disable-next-line: undefined-field
    if M.buf_settings.hlsearch then
      vim.cmd("set hlsearch")
    end
    ---@diagnostic disable-next-line: undefined-field
    if M.buf_settings.wrap then
      vim.cmd("set wrap")
    end
    ---@diagnostic disable-next-line: undefined-field
    vim.o.listchars = M.buf_settings.listchars
  end
  require("smear_cursor").toggle() -- off by default
end

return M
