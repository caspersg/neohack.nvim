local M = {}

M.get = function()
  return unpack(vim.api.nvim_win_get_cursor(0))
end

M.set = function(row, col)
  vim.api.nvim_win_set_cursor(0, { row, col - 1 })
end

return M
