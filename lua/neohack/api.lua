---@type Color string|RGB either a vim highlight name or list of love2d RGBA values

---@class Highlight
---@field fg Color|nil
---@field bg Color|nil

--- Cursor
--- @class Cursor
--- @field get fun(): integer, integer get the current cursor
--- @field set fun(row:integer, col:integer) set the cursor
--- @field animate fun(row:integer, col:integer, oldRow:integer, oldCol:integer) show the cursor
--- @field highlight_cursor fun(highlight:Highlight) highlight the cursor
--- @field write_cursor fun() write the cursor to the buffer

--- Render
--- @class Render
--- @field write_buf fun(lines:string[]) write the full buffer
--- @field write_pos fun(row:integer, col:integer, char:string) write a single character to the buffer
--- @field new_view fun(level:integer) create a new view for a level
--- @field setup_view fun(opts:table) setup the buffer with event handlers
--- @field unsetup_view fun() tear down the buffer and event handlers
--- @field create_color fun(name:string, rgb:RGB): Highlight create a color
--- @field create_background_color fun(name:string, rgb:RGB): Highlight create a color
--- @field set_highlight fun(row:integer, col:integer, highlight:Highlight) set highlight for a specific position

--- Keymaps
---@class Keymaps
---@field prompt fun(prompt:string):string get a string from the user
---@field dynamic_keymaps fun() set the keymaps
---@field in_sneak_mode fun(): boolean
---@field in_aim_mode fun(): boolean
---@field in_other_mode fun(): boolean
---@field get_mode fun(): string game mode

--- Async
---@class Async
---@field later fun(callback:fun()) defer a callback to be called later
---@field defer fun(callback:fun(), timeout:integer) defer a callback to be called after timeout
---@field get_time fun(): integer time in milliseconds

--- IO
---@class IO
---@field path fun(): string root path of data dir

--- Edits
---@class Edits
---@field handle_insert_enter fun()
---@field handle_insert fun()
---@field handle_insert_exit fun()
---@field handle_changed fun()
---@field handle_yanked  fun()

--- Api
---@field fun()
local M = {
  ---@type Cursor
  cursor = nil,
  ---@type Render
  render = nil,
  ---@type fun(...)
  notify = nil,
  ---@type fun(...)
  debug = nil,
  ---@type Keymaps
  keymaps = nil,
  ---@type Async
  async = nil,
  ---@type IO
  io = nil,
}

return M
