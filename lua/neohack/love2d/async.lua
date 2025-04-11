local M = {}

M.later = function(callback)
  callback()
end

M.defer = function(callback, timeout)
  callback()
end

return M
