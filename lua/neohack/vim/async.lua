local M = {}

M.get_time = function()
  -- TODO: confirm this actually works
  local seconds, microseconds = vim.loop.gettimeofday()
  return (seconds / 1000) + (microseconds * 1000)
end

M.later = function(callback)
  vim.schedule(callback)
end

M.defer = function(callback, timeout)
  vim.defer_fn(callback, timeout)
end

return M
