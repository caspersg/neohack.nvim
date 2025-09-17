local utils = require("neohack.utils")
local state = require("neohack.state")
local love_render = require("neohack.love2d.render")
local api = require("neohack.api")

---@class Pos
---@field row integer
---@field col integer

local M = {
  ---@type Pos
  pos = { row = 1, col = 1 },

  ---@type string
  mode = "walking",

  ---@type Highlight
  highlight = nil,
  ---@type Highlight
  default_highlight = nil,
}

M.init = function()
  M.default_highlight = api.render.create_background_color("cursor", {
    red = 155,
    green = 155,
    blue = 155,
    alpha = 125,
  })
  M.sneak_cursor = api.render.create_background_color("cursor", {
    red = 0,
    green = 50,
    blue = 255,
    alpha = 125,
  })
  M.aim_cursor = api.render.create_background_color("cursor", {
    red = 155,
    green = 0,
    blue = 0,
    alpha = 125,
  })
  M.other_cursor = api.render.create_background_color("cursor", {
    red = 0,
    green = 155,
    blue = 0,
    alpha = 125,
  })
end

M.get = function()
  return M.pos.row, M.pos.col
end

M.set = function(row, col, mode)
  -- TODO: initial render doesn't have colors
  -- TODO: on next floor, pos isn't set correctly
  M.pos = { row = row, col = col }
end

M.set_mode = function(mode)
  M.mode = mode
end

--- just show the cursor for animation purposes
M.animate = function(row, col, oldRow, oldCol)
  love_render.highlight_pos(oldRow, oldCol, nil)
  love_render.highlight_pos(row, col, M.highlight or M.default_highlight)
end

M.write_cursor = function()
  local hl = M.highlight -- default walking
  if M.mode == "sneaking" then
    hl = M.sneak_cursor
  elseif M.mode == "aiming" then
    hl = M.aim_cursor
  elseif M.mode == "other" then
    hl = M.other_cursor
  end
  love_render.highlight_pos(M.pos.row, M.pos.col, hl or M.default_highlight)
end

--- Move the cursor by a specified number of rows or columns
---@param row_delta integer
---@param col_delta integer
M.move = function(row_delta, col_delta)
  M.pos = {
    row = utils.bounded(M.pos.row + row_delta, 0, state.rows),
    col = utils.bounded(M.pos.col + col_delta, 0, state.cols),
  }
end

M.highlight_cursor = function(highlight)
  M.highlight = highlight

  api.async.later(function()
    M.reset_highlight()
  end)
end

M.reset_highlight = function()
  M.highlight = nil
end

---@type Cursor
return M
