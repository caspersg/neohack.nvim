local utils = require("neohack.utils")
local state = require("neohack.state")
local love_render = require("neohack.love2d.render")
local api = require("neohack.api")

local M = {
  row = 1,
  col = 1,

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
end

M.get = function()
  return M.row, M.col
end

M.set = function(row, col)
  -- TODO: if you move too quickly, this doesn't get reset and it leaves a trail
  -- You probably can't write in between frames, which makes sense.
  love_render.highlight_pos(M.row, M.col, nil) -- clear the previous cursor highlight
  M.row = row
  M.col = col
  M.write_cursor()
end

M.write_cursor = function()
  love_render.highlight_pos(M.row, M.col, M.highlight or M.default_highlight)
end

--- Move the cursor by a specified number of rows or columns
---@param row_delta integer
---@param col_delta integer
M.move = function(row_delta, col_delta)
  M.row = utils.bounded(M.row + row_delta, 0, state.rows)
  M.col = utils.bounded(M.col + col_delta, 0, state.cols)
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
