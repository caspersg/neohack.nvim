local M = {
  ---@type Display
  f = nil,
  cols = 0, -- x / width
  rows = 0, -- y / height
  ---@type table<integer, table<integer, RGB>> row,col to RGB
  highlights = {},
}

local utils = require("neohack.utils")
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
    for col_index = 1, #row do
      local char = string.sub(row, col_index, col_index)
      local fg_rgb = nil
      if M.highlights[row_index] then
        fg_rgb = M.highlights[row_index][col_index]
      end
      if fg_rgb then
        M.f:write(char, col_index, row_index, { fg_rgb.red, fg_rgb.green, fg_rgb.blue })
      else
        M.f:write(char, col_index, row_index)
      end
    end
  end

  M.highlights = {} -- clear color for next frame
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
  -- with wrap
  M.f:drawText(1, M.rows + 1, utils.concatenate_strings(...), M.cols)
end

M.setup_view = function(handlers) end

M.unsetup_view = function() end

--- Create a color
--- @param name string name of color
--- @param rgb table
--- @return table
M.create_color = function(name, rgb)
  return rgb -- noop
end

--- Create a background color
--- @param name string name to base the color on
--- @param rgb table
--- @return table
M.create_background_color = function(name, rgb)
  return rgb -- noop
end

--- Set highlight for a specific position
--- @param row integer
--- @param col integer
--- @param rgb RGB
M.set_highlight = function(row, col, rgb)
  -- M.f:setDefaultForegroundColor(rgb)
  local highlight_row = M.highlights[row]
  if not highlight_row then
    M.highlights[row] = {}
  end
  M.highlights[row][col] = rgb
end

return M
