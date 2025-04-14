local M = {}

local love_cursor = require("neohack.love2d.cursor")

M.dynamic_keymaps = function() end

---comment
---@return boolean
M.in_sneak_move = function()
  return false
end

M.keypress = function(key)
  if key == "j" then
    love_cursor.move(1, 0)
  elseif key == "k" then
    love_cursor.move(-1, 0)
  elseif key == "h" then
    love_cursor.move(0, -1)
  elseif key == "l" then
    love_cursor.move(0, 1)
  end
end

return M
