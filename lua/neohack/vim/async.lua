local M = {}

M.later = function(callback)
  vim.schedule(callback)
end

M.defer = function(callback, timeout)
  vim.defer_fn(callback, timeout)
end

return M
