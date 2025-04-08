--- Cursor
--- @class Cursor
--- @field get fun(): integer, integer get the current cursor
--- @field set fun(row:integer, col:integer) set the cursor
--- @field highlight_cursor fun(highlight:table) highlight the cursor

--- Render
--- @class Render
--- @field write_buf fun(lines:string[]) write the full buffer
--- @field new_view fun(level:integer) create a new view for a level

local M = {
  ---@type Cursor
  cursor = nil,
  ---@type Render
  render = nil,
  ---@type fun(...)
  notify = nil,
}

return M
