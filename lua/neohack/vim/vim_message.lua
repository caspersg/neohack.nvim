local utils = require("neohack.utils")
local M = {
  message_buf = nil,
}

---comment
M.open = function()
  vim.cmd("20 split")
  vim.cmd("enew")
  M.message_buf = vim.api.nvim_get_current_buf()
  vim.api.nvim_command("wincmd p")
end

---comment
---@param s string
---@return string[]
local function split_string_into_lines(s)
  local lines = {}
  for line in s:gmatch("([^\n]*)\n?") do
    if line ~= "\n" and #line > 0 then
      table.insert(lines, line)
    end
  end
  return lines
end

---comment
---comment
---@param ... any
M.send_to_message_buf = function(...)
  local values = ...
  if type(values) == "string" then
    values = { utils.concatenate_strings(...) }
  end

  vim.schedule(function()
    for _, value in ipairs(values) do
      vim.api.nvim_buf_set_lines(M.message_buf, -1, -1, false, split_string_into_lines(value))
    end
    local win_ids = vim.fn.win_findbuf(M.message_buf)
    if #win_ids > 0 then
      local win_id = win_ids[1]
      local line_count = vim.api.nvim_buf_line_count(M.message_buf)
      vim.api.nvim_win_set_cursor(win_id, { line_count, 0 })
    end
  end)
end

return M
