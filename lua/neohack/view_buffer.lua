local constant_defs = require("neohack.constant_defs")
--- all the interactions with the actual neovim buffer that is seen, ie the view
---

local M = {
  AutoCmdGroup = "NeoHackGameTick",
}

local state = require("neohack.state")

local namespace = vim.api.nvim_create_namespace("NeoHack")
local group = vim.api.nvim_create_augroup(M.AutoCmdGroup, { clear = true })
local api = require("neohack.api")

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

--- Set up the buffer with the given handlers
---@param bufnr integer
---@param buffer Buffer
---@param handlers table|nil
M.setup_buffer = function(bufnr, buffer, handlers)
  vim.api.nvim_set_current_buf(bufnr)

  M.remove_handlers(bufnr)
  if handlers ~= nil then
    M.add_handlers(bufnr, handlers)
  end
  M.set_buffer_settings(bufnr, buffer)
end

--- Unset the buffer and restore original settings
---@param bufnr integer
---@param buffer Buffer
M.unsetup_buffer = function(bufnr, buffer)
  M.remove_handlers(bufnr)
  M.restore_original_settings(bufnr, buffer)
end

--- Add handlers for a specific buffer
---@param bufnr integer
M.add_handlers = function(bufnr, handlers)
  if
    handlers.handle_moved
    and handlers.handle_insert
    and handlers.handle_insert_enter
    and handlers.handle_changed
    and handlers.handle_yanked
  then
    M.add_handler(bufnr, "CursorMoved", handlers.handle_moved)
    M.add_handler(bufnr, "TextChangedI", handlers.handle_insert)
    M.add_handler(bufnr, "InsertEnter", handlers.handle_insert_enter)
    -- changed is part of CursorMoved now
    -- M.add_handler(bufnr, "TextChanged", handlers.handle_changed)
    M.add_handler(bufnr, "TextYankPost", handlers.handle_yanked)
  else
    error("missing handlers")
  end
end

--- Remove handlers for a specific buffer
---@param bufnr integer
M.remove_handlers = function(bufnr)
  vim.api.nvim_clear_autocmds({ group = M.AutoCmdGroup, buffer = bufnr })
end

M.add_handler = function(bufnr, event, func)
  vim.api.nvim_create_autocmd(event, {
    group = group,
    buffer = bufnr,
    callback = func,
  })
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

--- Write the buffer content based on the cells for a specific buffer
---comment
---@param bufnr integer
---@param cells Entity[][]
M.write_buf = function(bufnr, cells)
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
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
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
    vim.schedule(function()
      vim.api.nvim_buf_add_highlight(bufnr, namespace, highlight, row - 1, col - 1, col)
    end)
  end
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
  --TODO: fix clearing too many highlights, keeping hurt highlight is better
  -- vim.defer_fn(function()
  -- vim.api.nvim_buf_clear_namespace(bufnr, namespace, row - 1, row)
  -- end, timeout)
end

---comment
---@param row integer
---@param col integer
M.set_cursor = function(row, col)
  api.cursor.set(row, col)
end

---comment
M.move_prev_cursor = function()
  -- TODO: show the bouncing effect using smear-cursor
  -- vim.defer_fn(function()
  M.set_cursor(state.prev_cursor.row, state.prev_cursor.col)
  -- end, 10)
end

M.show_char_at_pos = function(row, col, char)
  vim.api.nvim_buf_set_text(state.current_bufnr, row - 1, col - 1, row - 1, col, { char })
end

-- TODO: do we need to save/restore buffer settings anymore with a copy of the buffer?
---comment
---@param bufnr integer
---@param buffer Buffer
---@return integer bufnr
M.set_buffer_settings = function(bufnr, buffer)
  local winnr = 0
  if not bufnr then
    error("No buffer found")
  end
  buffer.buf_settings = {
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
---comment
---@param bufnr integer
---@param buffer Buffer
M.restore_original_settings = function(bufnr, buffer)
  if not bufnr then
    error("No buffer found")
  end
  vim.api.nvim_buf_clear_namespace(bufnr, namespace, 0, -1)

  if buffer.buf_settings then
    ---@diagnostic disable-next-line: undefined-field
    vim.api.nvim_buf_set_option(bufnr, "spell", buffer.buf_settings.spell)
    ---@diagnostic disable-next-line: undefined-field
    if buffer.buf_settings.spell then
      vim.cmd("set spell")
    end
    ---@diagnostic disable-next-line: undefined-field
    if buffer.buf_settings.hlsearch then
      vim.cmd("set hlsearch")
    end
    ---@diagnostic disable-next-line: undefined-field
    if buffer.buf_settings.wrap then
      vim.cmd("set wrap")
    end
    ---@diagnostic disable-next-line: undefined-field
    vim.o.listchars = buffer.buf_settings.listchars
    vim.o.statusline = buffer.buf_settings.status_line
    vim.o.laststatus = buffer.buf_settings.laststatus
  end
end

return M
