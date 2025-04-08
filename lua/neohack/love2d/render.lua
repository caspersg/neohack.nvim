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
---@param bufnr integer
---@param lines string[]
M.write_buf = function(bufnr, lines)
  for row_index, row in ipairs(lines) do
    M.f:write(row, 1, row_index)
    -- do not wrap
    -- M.f:drawText(1, row_index, row)
  end
end

---@param ... any
M.notify = function(...)
  local msg = table.concat(..., " ")
  -- wrap
  M.f:drawText(1, M.rows + 1, msg, M.cols)
end

return M
