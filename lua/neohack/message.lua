local M = {
  notify_func = nil,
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
---comment
---@param ... any
M.notify = function(...)
  M.notify_func({ ... })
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
  local message = table.concat(..., " ")
  vim.schedule(function()
    vim.api.nvim_buf_set_lines(M.message_buf, -1, -1, false, split_string_into_lines(message))
    local win_ids = vim.fn.win_findbuf(M.message_buf)
    if #win_ids > 0 then
      local win_id = win_ids[1]
      local line_count = vim.api.nvim_buf_line_count(M.message_buf)
      vim.api.nvim_win_set_cursor(win_id, { line_count, 0 })
    end
  end)
end

return M
