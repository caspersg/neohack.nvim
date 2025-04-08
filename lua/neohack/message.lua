local state = require("neohack.state")
local api = require("neohack.api")

local M = {}

---comment
---comment
---@param ... any
M.notify = function(...)
  api.notify({ ... })
end

M.debug = function(...)
  if state.debug then
    local args = { ... }
    table.insert(args, 1, "DEBUG:")
    api.notify(args)
  end
end

return M
