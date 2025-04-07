--- Cursor
--- @class Cursor
--- @field get fun(): integer, integer get the current cursor
--- @field set fun(row:integer, col:integer) set the cursor

local M = {
  ---@type Cursor
  cursor = nil,
}

return M
