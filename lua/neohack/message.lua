local state = require("neohack.state")

local M = {
  notify_func = nil,
}

---comment
---comment
---@param ... any
M.notify = function(...)
  M.notify_func({ ... })
end

M.debug = function(...)
  if state.debug then
    local args = { ... }
    table.insert(args, 1, "DEBUG:")
    M.notify_func(args)
  end
end

return M
