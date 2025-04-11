local M = {
  ---@type Display
  f = nil,
  cols = 0, -- x / width
  rows = 0, -- y / height
}
local ROT = require("lib.rotLove.rot")

M.init = function(rows, cols, messageRows)
  M.f = ROT.Display(cols, rows + messageRows)
  M.cols = cols
  M.rows = rows
end

--- write the full set of lines to the buffer
---@param lines string[]
M.write_buf = function(lines)
  for row_index, row in ipairs(lines) do
    M.f:write(row, 1, row_index)
    -- do not wrap
    -- M.f:drawText(1, row_index, row)
  end
end

--- Write a single character to the buffer at the specified position
---@param row integer
---@param col integer
---@param char string a single char
M.write_pos = function(row, col, char)
  M.f:write(char, col, row)
end

M.new_view = function(level) end

---@param ... any
M.notify = function(...)
  local msg = table.concat(..., " ")
  -- wrap
  M.f:drawText(1, M.rows + 1, msg, M.cols)
end

M.setup_view = function(handlers) end

M.unsetup_view = function() end

M.set_highlight = function(row, col, highlight) end

return M
