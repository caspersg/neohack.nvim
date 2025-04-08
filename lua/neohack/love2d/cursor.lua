local M = {
  row = 0,
  col = 0,
}

M.get = function()
  return M.row, M.col
end

M.set = function(row, col)
  M.row = row
  M.col = col
end

M.highlight_cursor = function(highlight) end

---@type Cursor
return M
