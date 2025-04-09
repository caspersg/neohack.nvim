--- Cursor
--- @class Cursor
--- @field get fun(): integer, integer get the current cursor
--- @field set fun(row:integer, col:integer) set the cursor
--- @field highlight_cursor fun(highlight:table) highlight the cursor

--- Render
--- @class Render
--- @field write_buf fun(lines:string[]) write the full buffer
--- @field new_view fun(level:integer) create a new view for a level
--- @field setup_view fun(opts:table) setup the buffer with event handlers
--- @field unsetup_view fun() tear down the buffer and event handlers
--- @field set_highlight fun(row:integer, col:integer, highlight:string) set highlight for a specific position

--- Keymaps
---@class Keymaps
---@field dynamic_keymaps fun() set the keymaps
---@field in_sneak_move fun(): boolean

local M = {
  ---@type Cursor
  cursor = nil,
  ---@type Render
  render = nil,
  ---@type fun(...)
  notify = nil,
  ---@type Keymaps
  keymaps = nil,
}

return M
