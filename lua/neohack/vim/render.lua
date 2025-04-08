local view_buffer = require("neohack.vim.view_buffer")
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

--- Set up the buffer with the given handlers
---@param handlers table|nil
M.setup_view = function(handlers)
  vim.api.nvim_set_current_buf(0)

  view_buffer._remove_handlers(0)
  if handlers ~= nil then
    view_buffer._add_handlers(0, handlers)
  end
  view_buffer._set_buffer_settings()
end

--- Unset the buffer and restore original settings
M.unsetup_view = function()
  view_buffer._remove_handlers(0)
  -- M._restore_original_settings(buffer)
end

return M
