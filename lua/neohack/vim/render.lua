local M = {}

local message = require("neohack.vim.vim_message")

M.open_ui = function()
  vim.cmd("silent! only")
  message.open()
  vim.fn.setreg('"', "")
end

return M
