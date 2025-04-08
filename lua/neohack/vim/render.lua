local M = {
  ---@type table<number, integer> level to bufnr
  levels = {},
}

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

---comment
---@param level integer
M.new_view = function(level)
  local new_bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_set_current_buf(new_bufnr)
  M.levels[level] = new_bufnr
end

return M
