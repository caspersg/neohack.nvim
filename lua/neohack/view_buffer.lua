local constant_defs = require("neohack.constant_defs")
--- all the interactions with the actual neovim buffer that is seen, ie the view
---

local M = {
  AutoCmdGroup = "NeoHackGameTick",
}

local defs = require("neohack.defs")
local state = require("neohack.state")

local namespace = vim.api.nvim_create_namespace("NeoHack")
local group = vim.api.nvim_create_augroup(M.AutoCmdGroup, { clear = true })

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
end

--- Remove handlers for a specific buffer
---@param bufnr integer
M.remove_handlers = function(bufnr)
  vim.api.nvim_clear_autocmds({ group = M.AutoCmdGroup, buffer = bufnr })
end

M.add_handler = function(buffer, event, func)
  vim.api.nvim_create_autocmd(event, {
    group = group,
    buffer = buffer.bufnr,
    callback = func,
  })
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

--- Write the buffer content based on the cells for a specific buffer
---comment
---@param bufnr integer
---@param cells Entity[][]
M.write_buf = function(bufnr, cells)
  local lines = {}
  for row_index, row in ipairs(cells) do
    local value = {}
    for _, col in ipairs(row) do
      if col.movement.visible then
        table.insert(value, col.movement.char)
      elseif col.movement.seen then
        table.insert(value, col.movement.char)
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
    vim.defer_fn(function()
      vim.api.nvim_buf_add_highlight(bufnr, namespace, highlight, row - 1, col - 1, col)
    end, 1)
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
---@param bufnr integer
---@param buffer Buffer
---@return integer bufnr
M.setup_game_buffer = function(bufnr, buffer)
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
