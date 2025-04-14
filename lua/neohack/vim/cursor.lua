local M = {}

local vim_render = require("neohack.vim.render")

local cursorline_hl = vim.api.nvim_get_hl(0, { name = "CursorLine", link = false })
local cursorcolumn_hl = vim.api.nvim_get_hl(0, { name = "CursorColumn", link = false })

M.get = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  return row, col
end

M.set = function(row, col)
  vim.api.nvim_win_set_cursor(0, { row, col - 1 })
end

--- Highlight cursor line and column with specific settings
---@param rgbs table
M.highlight_cursor = function(rgbs)
  local highlight = {
    bg = vim_render.rgb_to_hex(rgbs.bg),
  }
  vim.api.nvim_set_hl(0, "CursorLine", highlight)
  vim.api.nvim_set_hl(0, "CursorColumn", highlight)

  vim.schedule(function()
    vim.api.nvim_set_hl(0, "CursorLine", cursorline_hl)
    vim.api.nvim_set_hl(0, "CursorColumn", cursorcolumn_hl)
  end)
end

---@type Cursor
return M
