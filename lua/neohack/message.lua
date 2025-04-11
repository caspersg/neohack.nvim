local state = require("neohack.state")
local api = require("neohack.api")

local M = {}

---comment
---comment
---@param ... any
M.notify = function(...)
  api.notify(...)
end

M.debug = function(...)
  if state.debug then
    api.notify("DEBUG:", ...)
  end
end

return M
