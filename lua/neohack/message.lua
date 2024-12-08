local M = {
  notify_func = nil,
}

M.notify = function(message)
  M.notify_func(message)
end

return M
