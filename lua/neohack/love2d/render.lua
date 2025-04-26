local utils = require("neohack.utils")
local ROT = require("lib.rotLove.rot")

local M = {
  -- ---@type Display
  -- f = nil,
  ---@type integer
  cols = 0, -- x / width
  ---@type integer
  rows = 0, -- y / height
  ---@type integer
  messageRows = 0,
  ---@type table<integer, table<integer, Highlight>> row,col to Highlight
  highlights = {},
  ---@type string[]
  messages = {},
  --@type string[]
  menu = {},
}

M.scale = 1
M.charWidth = 9 * M.scale
M.charHeight = 16 * M.scale
M.messageX = 10

M.derive_grid = function()
  love.window.setFullscreen(true)
  local resX, resY = love.graphics.getDimensions()
  local rows = math.floor((resY / M.charHeight) - M.messageX - 1) --56
  local cols = math.floor(resX / M.charWidth) --213
  return rows, cols, M.messageX, M.scale
end

M.init = function(rows, cols, messageRows, scale)
  -- M.f = ROT.Display(cols, rows + messageRows + 1)
  -- for 1080p 1.1
  local fg = { 0.9, 0.9, 0.9 }
  local bg = { 0.1, 0.1, 0.1 }
  local vsync = 1
  local fsaa = 0
  local mode = {
    fullscreen = true,
    vsync = 1,
    msaa = fsaa,
  }
  -- M.f = ROT.Display(cols, rows + messageRows + 1, scale, fg, bg, mode, vsync, fsaa)

  M.cols = cols
  M.rows = rows
  M.messageRows = messageRows

  local font = love.graphics.newFont("inconsolata.ttf", 18)
  if font then
    love.graphics.setFont(font)
  end

  -- love.graphics.setFont(font)
  -- M.text = love.graphics.newText(font)
  -- M.text:add({ { 1, 1, 1 }, "Hello World!" }, 0, 0)
end

---@param rgb RGB
---@return float[]|nil
M.to_love_color = function(rgb)
  if rgb == nil then
    return nil
  end
  return {
    rgb.red / 255,
    rgb.green / 255,
    rgb.blue / 255,
    (rgb.alpha and (rgb.alpha / 255)) or 1,
  }
end

local invert_fg = { 0.1, 0.1, 0.1 }
local invert_bg = { 0.9, 0.9, 0.9 }

--- write the full set of lines to the buffer
---@param lines string[]
M.write_buf = function(lines)
  for row_index, row in ipairs(lines) do
    -- TODO: waaay faster, but can't do per char colors
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(row, 0, (row_index - 1) * M.charHeight)
    -- for col_index = 1, #row do
    -- local char = string.sub(row, col_index, col_index)
    -- TODO: setting highlights is slow
    -- M.f:write(char, col_index, row_index, M.get_fg(row_index, col_index), M.get_bg(row_index, col_index))
    -- M.f:write(char, col_index, row_index)

    -- M.highlight_pos(row_index, col_index)
    -- love.graphics.setColor(unpack(M.get_fg(row_index, col_index)))
    -- love.graphics.setColor(0.1, 0.1, 0.1)
    -- love.graphics.print(char, (col_index - 1) * M.charWidth, (row_index - 1) * M.charHeight)
    -- end
  end

  -- TODO: is this actually needed? it stops the cursor from showing the fg color
  -- M.highlights = {} -- clear color for next frame
end

M.write_messages = function()
  if M.menu ~= nil and #M.menu > 0 then
    return
  end
  -- M.f:clear(" ", 1, M.rows + 1, M.cols, M.messageRows)
  for row, msg in ipairs(M.messages) do
    -- TODO: wrap?
    -- M.f:drawText(1, M.rows + 1 + row, utils.concatenate_strings(msg), M.cols)
    local write_row = M.rows + row - 1
    -- M.f:drawText(1, write_row, utils.concatenate_strings(msg))
    love.graphics.setColor(1, 1, 1)
    love.graphics.print(msg, 4, write_row * M.charHeight)
  end
end

--- show a menu, overwriting notify messes temporarily
M.write_menu = function()
  -- menu overrides messages and status line
  if M.menu == nil or #M.menu == 0 then
    return
  end
  -- M.f:clear(" ", 1, M.rows + 1, M.cols, M.messageRows + 1)
  love.graphics.setColor(0, 1, 0) -- Set text color to green
  for row, msg in ipairs(M.menu) do
    -- TODO: wrap?
    local write_row = M.rows + row - 1
    -- M.f:drawText(1, write_row, utils.concatenate_strings(msg))
    love.graphics.print(msg, 4, write_row * M.charHeight)
  end

  love.graphics.setLineWidth(1)
  local width, height = love.graphics.getDimensions()
  local top_of_messages = M.rows * M.charHeight
  love.graphics.line(
    0,
    top_of_messages,
    width - 1, -- why does this look better than width-2
    top_of_messages,
    width - 2,
    height - 1,
    0,
    height - 1,
    0,
    top_of_messages
  )
end

M.write_status_line = function(status)
  if M.menu ~= nil and #M.menu > 0 then
    return
  end
  status = status .. string.rep(" ", M.cols - #status)
  -- M.f:write(status, 1, M.rows + M.messageRows + 1, invert_fg, invert_bg)

  love.graphics.setColor(0.9, 0.9, 0.9)
  love.graphics.rectangle("fill", 0, (M.rows + M.messageRows) * M.charHeight, M.cols * M.charWidth, M.charHeight)

  love.graphics.setColor(0.1, 0.1, 0.1)
  love.graphics.print(status, 4, (M.rows + M.messageRows) * M.charHeight - 2)
end

M.draw_ui = function()
  love.graphics.setLineWidth(1)
  local width, _ = love.graphics.getDimensions()
  local top_of_messages = M.rows * M.charHeight
  love.graphics.setColor(0.9, 0.9, 0.9)
  love.graphics.line(0, top_of_messages, width, top_of_messages)
end

--- Write a single character to the buffer at the specified position
---@param row integer
---@param col integer
---@param char string a single char
M.write_pos = function(row, col, char)
  -- M.f:write(char, col, row)
end

--- set the bg highlight at pos, or clear with nil
---@param row integer
---@param col integer
---@param highlight Highlight|nil
M.highlight_pos = function(row, col, highlight)
  local bg = M.get_bg(row, col)
  if highlight then
    bg = highlight.bg
  end
  -- M.f:write(M.f:getCharacter(col, row), col, row, M.get_fg(row, col), bg)

  if bg then
    love.graphics.setColor(unpack(bg))
    love.graphics.rectangle("fill", (col - 1) * M.charWidth, (row - 1) * M.charHeight, M.charWidth, M.charHeight)
  end
end

M.new_view = function(level) end

--- send a message to a user
---@param ... any
M.notify = function(...)
  for _, value in ipairs({ ... }) do
    table.insert(M.messages, #M.messages + 1, value)
    if #M.messages > M.messageRows then
      table.remove(M.messages, 1)
    end
  end
end

---@param ... any
M.debug = function(...)
  for _, value in ipairs({ ... }) do
    print(value)
  end
end

M.set_menu = function(menu)
  M.menu = menu
  while #M.menu > M.messageRows + 1 do
    table.remove(M.menu, 1)
  end
end

M.setup_view = function(handlers) end

M.unsetup_view = function() end

--- Create a color
--- @param name string name of color
--- @param rgb RGB
--- @return Highlight
M.create_color = function(name, rgb)
  return {
    fg = M.to_love_color(rgb),
  }
end

--- Create a background color
--- @param name string name to base the color on
--- @param rgb RGB
--- @return Highlight
M.create_background_color = function(name, rgb)
  return {
    bg = M.to_love_color(rgb),
  }
end

--- Set highlight for a specific position
--- @param row integer
--- @param col integer
--- @param highlight Highlight
M.set_highlight = function(row, col, highlight)
  -- M.f:setDefaultForegroundColor(rgb)
  if not M.highlights[row] then
    M.highlights[row] = {}
  end
  M.highlights[row][col] = highlight
end

--- get the fg highlight at pos
---@param row integer
---@param col integer
---@return float[]
M.get_fg = function(row, col)
  if M.highlights[row] and M.highlights[row][col] then
    return M.highlights[row][col].fg
  end
  return { 1, 1, 1, 1 }
end

--- get the bg highlight at pos
---@param row integer
---@param col integer
---@return float[]
M.get_bg = function(row, col)
  if M.highlights[row] and M.highlights[row][col] then
    return M.highlights[row][col].bg
  end
  return { 0, 0, 0, 1 }
end

return M
