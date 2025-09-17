local M = {}

M.get_time = function()
  return vim.loop.now()
end

M.later = function(callback)
  vim.schedule(callback)
end

M.defer = function(callback, timeout)
  vim.defer_fn(callback, timeout)
end

local timer = vim.loop.new_timer()
M.loop = function(callback, timeout)
  timer:start(0, timeout, vim.schedule_wrap(callback))
end

M.loop_stop = function()
  timer:stop()
  timer:close()
end

return M
