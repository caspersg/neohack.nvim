local M = {}

M.path = function()
  return love.filesystem.getSourceBaseDirectory() .. "/"
end

return M
