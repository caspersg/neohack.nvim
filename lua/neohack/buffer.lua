--- all the interactions with the buffer that backs the map
---

local M = {
  lines = {},
  buf_settings = nil,
  handle_moved = nil,
  handle_insert = nil,
  handle_changed = nil,
  handle_yanked = nil,
  AutoCmdGroup = "NeoHackGameTick",
}

local defs = require("neohack.defs")
local message = require("neohack.message")
local state = require("neohack.state")
local namespace = vim.api.nvim_create_namespace("NeoHack")
local group = vim.api.nvim_create_augroup(M.AutoCmdGroup, { clear = true })

M.add_handlers = function()
  if M.handle_moved and M.handle_insert and M.handle_changed and M.handle_yanked then
    M.add_moved_handlers()
    M.add_insert_handlers()
    M.add_change_handlers()
    M.add_yank_handlers()
  end
end

M.remove_handlers = function()
  vim.api.nvim_clear_autocmds({ group = M.AutoCmdGroup })
end

M.add_moved_handlers = function()
  vim.api.nvim_create_autocmd({
    "CursorMoved",
  }, {
    group = group,
    buffer = 0,
    callback = function()
      M.remove_handlers()
      M.handle_moved()
      M.add_handlers()
    end,
  })
end

M.add_insert_handlers = function()
  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = group,
    buffer = 0,
    callback = function()
      M.handle_insert()
      vim.schedule(function()
        M.write_buf()
      end)
    end,
  })
end

M.add_change_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextChanged",
  }, {
    group = group,
    buffer = 0,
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

M.add_yank_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextYankPost",
  }, {
    group = group,
    buffer = 0,
    callback = function()
      M.remove_handlers()
      M.handle_yanked()
      M.add_handlers()
    end,
  })
end

M.copy_buffer = function()
  local current_bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(current_bufnr, 0, -1, false)
  local new_bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_buf_set_lines(new_bufnr, 0, -1, false, lines)
  vim.api.nvim_set_current_buf(new_bufnr)
  return new_bufnr
end

---apply the callback to move to the next frame
---@param callback function
M.tick = function(callback)
  -- can't read into buf, as it overwrites hidden state
  -- M.read_buf()

  callback()

  M.write_buf()
end

M.read_buf = function()
  M.lines = {} -- clear the previous buffer
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  for index, value in ipairs(lines) do
    local result = {}
    for i = 1, #value do
      result[i] = defs.to_pos(value:sub(i, i))
    end
    M.lines[index] = result
  end
end

M.write_buf = function()
  local lines = {}
  for row_index, row in ipairs(M.lines) do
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
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end

M.get_thing_at = function(row, col)
  local line = M.lines[row]
  if not line then
    return nil
  end
  return line[col]
end

---get the character at a position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return string|nil single char
M.get_char_at = function(row, col)
  local thing = M.get_thing_at(row, col)
  if not thing then
    return nil
  end
  local char = thing.char
  -- TODO: do we need to return player here?
  local cursorRow, cursorCol = unpack(vim.api.nvim_win_get_cursor(0))
  cursorCol = cursorCol + 1
  if row == cursorRow and col == cursorCol then
    return defs.player
  else
    return char
  end
end

--- get cursor position and char under cursor
---@return integer -- 1 indexed
---@return integer -- 1 indexed
---@return string -- single char
M.get_under_cursor = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  -- TODO: deal with empty lines
  local char_under_cursor = M.lines[row][col].char
  -- message.notify("on " .. row .. " " .. col .. " " .. char_under_cursor)
  return row, col, char_under_cursor
end

--- replace the char
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param thing any the item or enemy or whatever
M.replace_char_at = function(row, col, thing)
  M.lines[row][col] = thing
end

M.insert_char_at = function(row, col, new_char)
  table.insert(M.lines[row], col, defs.to_pos(new_char))
end

M.set_highlight = function(row, col, highlight)
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  if highlight then
    vim.defer_fn(function()
      -- message.notify("hi " .. row .. " " .. col)
      vim.api.nvim_buf_add_highlight(0, namespace, highlight, row - 1, col - 1, col)
    end, 1)
  end
end

M.highlight_cursor = function(highlight)
  vim.api.nvim_set_hl(0, "CursorLine", highlight)
  vim.api.nvim_set_hl(0, "CursorColumn", highlight)

  vim.defer_fn(function()
    vim.api.nvim_set_hl(0, "CursorLine", M.buf_settings.cursorline_hl)
    vim.api.nvim_set_hl(0, "CursorColumn", M.buf_settings.cursorcolumn_hl)
  end, 50)
end

M.highlight_hit = function(row, col, highlight, timeout)
  M.set_highlight(row, col, highlight)
  -- TODO: use custom highlight
  -- vim.api.nvim_buf_add_highlight(0, namespace, "NeoHackHit", row, col-1, col)
  -- Remove the virtual text after 500ms
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(0, namespace, row - 1, row)
  end, timeout)
end

M.set_cursor = function(row, col)
  vim.api.nvim_win_set_cursor(0, { row, col - 1 })
end

M.move_prev_cursor = function()
  -- TODO: show the bouncing effect using smear-cursor
  -- vim.defer_fn(function()
  M.set_cursor(state.prev_cursor.row, state.prev_cursor.col)
  -- end, 10)
end

-- TODO: do we need to save/restore buffer settings anymore with a copy of the buffer?
M.setup_game_buffer = function()
  local bufnr = 0
  M.buf_settings = {
    spell = vim.wo[bufnr].spell,
    hlsearch = vim.api.nvim_get_option("hlsearch"),
    wrap = vim.wo[bufnr].wrap,
    listchars = vim.o.listchars,
    cursorline_hl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false }),
    cursorcolumn_hl = vim.api.nvim_get_hl(0, { name = "CursorColumn", link = false }),
  }

  vim.api.nvim_buf_clear_namespace(bufnr, -1, 0, -1)

  vim.api.nvim_buf_set_option(0, "cursorline", true)
  vim.api.nvim_buf_set_option(0, "cursorcolumn", true)

  vim.api.nvim_buf_set_option(bufnr, "spell", false)
  vim.cmd.nohlsearch()
  vim.cmd("set nowrap")
  vim.o.listchars = ""
  -- TODO: disable code complete

  require("smear_cursor").setup({ cursor_color = "#178f11", normal_bg = "#282828" })
  -- require("smear_cursor").setup({ cursor_color = "#ff8800", stiffness = 0.9, trailing_stiffness = 0.1, trailing_exponent = 1, gamma = 1, volume_reduction_exponent = -0.1, })
  return bufnr
end

M.restore_original_settings = function()
  local bufnr = 0
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)

  if M.buf_settings then
    vim.api.nvim_buf_set_option(bufnr, "spell", M.buf_settings.spell)
    if M.buf_settings.spell then
      vim.cmd("set spell")
    end
    if M.buf_settings.hlsearch then
      vim.cmd("set hlsearch")
    end
    if M.buf_settings.wrap then
      vim.cmd("set wrap")
    end
    vim.o.listchars = M.buf_settings.listchars
  end
  require("smear_cursor").toggle() -- off by default
end

return M
