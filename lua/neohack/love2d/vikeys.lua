local buffer = require("neohack.buffer")
local state = require("neohack.state")

local M = {}

--- find start of next word
---@param cursor_row any
---@param cursor_col any
---@return integer|nil
---@return integer|nil
M.word = function(cursor_row, cursor_col)
  local lines = buffer.cells_to_render(buffer.buffers[state.current_level].cells)
  local found_space = false
  for row_index = cursor_row, #lines do
    local line = lines[row_index]
    for col_index = cursor_col, #line do
      local char = string.sub(line, col_index, col_index)
      if found_space and char ~= " " then
        return row_index, col_index
      elseif char == " " then
        found_space = true
      end
    end
    found_space = true -- newline counts as space
    cursor_col = 1
  end
  return nil, nil
end

--- find start of next word
---@param cursor_row any
---@param cursor_col any
---@return integer|nil
---@return integer|nil
M.back_word = function(cursor_row, cursor_col)
  local lines = buffer.cells_to_render(buffer.buffers[state.current_level].cells)
  local found_space = false
  for row_index = cursor_row, 1, -1 do
    local line = lines[row_index]
    for col_index = cursor_col, 1, -1 do
      local char = string.sub(line, col_index, col_index)
      if found_space and char ~= " " then
        return row_index, col_index
      elseif char == " " then
        found_space = true
      end
    end
    found_space = true -- newline counts as space
    cursor_col = #line
  end
  return nil, nil
end

return M
