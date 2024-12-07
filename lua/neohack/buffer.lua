--- all the interactions with the buffer that backs the map
---

local M = {
  lines = {},
  buf_settings = nil,
}

local defs = require("neohack.defs")
local state = require("neohack.state")
local namespace = vim.api.nvim_create_namespace("NeoHack")

---apply the callback to move to the next frame
---@param callback function
M.tick = function(callback)
  M.read_buf()

  callback()

  M.write_buf()
end

M.read_buf = function()
  M.lines = {} -- clear the previous buffer
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  for index, value in ipairs(lines) do
    local result = {}
    for i = 1, #value do
      result[i] = value:sub(i, i)
    end
    M.lines[index] = result
  end
end

M.write_buf = function()
  local lines = {}
  for index, value in ipairs(M.lines) do
    lines[index] = table.concat(value)
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
end

---get the character at a position
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return string|nil single char
M.get_char_at = function(row, col)
  local line = M.lines[row]
  if not line then
    return nil
  end
  local char = line[col]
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
  local char_under_cursor = M.lines[row][col]
  -- print("on " .. row .. " " .. col .. " " .. char_under_cursor)
  return row, col, char_under_cursor
end

--- replace the char
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param new_char string single char
M.replace_char_at = function(row, col, new_char)
  M.lines[row][col] = new_char
end

M.set_highlight = function(row, col, highlight)
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  if highlight then
    vim.defer_fn(function()
      -- print("hi " .. row .. " " .. col)
      vim.api.nvim_buf_add_highlight(0, namespace, highlight, row - 1, col - 1, col)
    end, 1)
  end
end

M.highlight_hit = function(row, col)
  M.set_highlight(row, col, "CurSearch")
  -- TODO: use custom highlight
  -- vim.api.nvim_buf_add_highlight(0, namespace, "NeoHackHit", row, col-1, col)
  -- Remove the virtual text after 500ms
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(0, namespace, row - 1, row)
  end, 200)
end

M.move_prev_cursor = function()
  -- TODO: show the bouncing effect
  -- vim.defer_fn(function()
  vim.api.nvim_win_set_cursor(0, { state.prev_cursor.row, state.prev_cursor.col - 1 })
  -- end, 200)
end

-- TODO: do we need to save/restore buffer settings anymore with a copy of the buffer?
M.disable_buf_features = function()
  local bufnr = 0
  M.buf_settings = {
    syntax = vim.api.nvim_buf_get_option(bufnr, "syntax"),
    treesitter = require("nvim-treesitter.configs").get_module("highlight").enable,
    lsp = vim.lsp.get_clients(),
    filetype = vim.api.nvim_buf_get_option(bufnr, "filetype"),
    spell = vim.wo[bufnr].spell,
    hlsearch = vim.api.nvim_get_option("hlsearch"),
    wrap = vim.wo[bufnr].wrap,
    listchars = vim.o.listchars,
  }
  vim.api.nvim_buf_set_option(bufnr, "syntax", "OFF")
  require("nvim-treesitter.configs").setup({ highlight = { enable = false } })
  vim.lsp.stop_client(vim.lsp.get_clients())
  vim.api.nvim_buf_clear_namespace(bufnr, -1, 0, -1)

  vim.api.nvim_buf_set_option(bufnr, "filetype", "text")
  vim.api.nvim_buf_set_option(bufnr, "spell", false)
  vim.cmd("syntax off")
  vim.cmd.nohlsearch()
  vim.cmd("set nowrap")
  vim.cmd("LspStop")

  -- TODO: disable code complete
  vim.o.listchars = ""
  -- vim.api.nvim_buf_clear_namespace(0, -1, 0, -1)
  -- M.highlight_hit(1, 1)
end

M.enable_buf_features = function()
  local bufnr = 0
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)

  if M.buf_settings then
    vim.api.nvim_buf_set_option(bufnr, "filetype", M.buf_settings.filetype)
    if M.buf_settings.syntax ~= "OFF" then
      vim.api.nvim_buf_set_option(bufnr, "syntax", M.buf_settings.syntax)
    end
    if M.buf_settings.treesitter then
      require("nvim-treesitter.configs").setup({ highlight = { enable = true } })
    end
    -- for _, client in pairs(M.buf_settings.lsp) do
    --   vim.lsp.buf_attach_client(bufnr, client.id)
    -- end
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

    -- TODO: need to reload buffer then LspRestart
    -- probably better to just kill the buffer
    if M.buf_settings.lsp then
      vim.defer_fn(function()
        vim.cmd("LspRestart")
      end, 5000)
    end
  end
end

return M
