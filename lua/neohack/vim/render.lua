local M = {}

local message = require("neohack.vim.vim_message")

--- Open the UI elements
M.open_ui = function()
  vim.cmd("silent! only")
  message.open()
  vim.fn.setreg('"', "")
end

--- write the full set of lines to the buffer
---@param lines string[]
M.write_buf = function(lines)
  local current_bufnr = 0
  vim.api.nvim_buf_set_lines(current_bufnr, 0, -1, false, lines)
end

return M
