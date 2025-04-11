local M = {
  row = 1,
  col = 1,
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
