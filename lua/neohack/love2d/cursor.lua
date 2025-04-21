local utils = require("neohack.utils")
local state = require("neohack.state")
local love_render = require("neohack.love2d.render")
local api = require("neohack.api")

---@class Pos
---@field row integer
---@field col integer

local M = {
  ---@type Pos[]
  positions = { { row = 1, col = 1 } },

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
  local latest = M.positions[1]
  return latest.row, latest.col
end

M.set = function(row, col)
  -- TODO: initial render doesn't have colors
  -- TODO: on next floor, pos isn't set correctly
  table.insert(M.positions, 1, { row = row, col = col })
end

--- just show the cursor for animation purposes
M.animate = function(row, col)
  love_render.highlight_pos(row, col, M.highlight or M.default_highlight)
end

M.write_cursor = function()
  for i = #M.positions, 1, -1 do
    local pos = M.positions[i]
    if i == 1 then
      love_render.highlight_pos(pos.row, pos.col, M.highlight or M.default_highlight)
    else
      love_render.highlight_pos(pos.row, pos.col, nil)
    end
  end
  -- TODO: can positions be used for C-o C-i ?
  M.positions = { M.positions[1] }
end

--- Move the cursor by a specified number of rows or columns
---@param row_delta integer
---@param col_delta integer
M.move = function(row_delta, col_delta)
  local latest = M.positions[1]
  table.insert(M.positions, 1, {
    row = utils.bounded(latest.row + row_delta, 0, state.rows),
    col = utils.bounded(latest.col + col_delta, 0, state.cols),
  })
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
