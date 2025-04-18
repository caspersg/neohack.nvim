local state = require("neohack.state")
local api = require("neohack.api")

local M = {}

--- Show the user a message
---@param ... any
M.notify = function(...)
  api.notify(...)
end

--- for dev
---@param ... unknown
M.debug = function(...)
  if state.debug then
    api.debug("DEBUG:", ...)
  end
end

--- trace game behaviour
---@param ... unknown
M.trace = function(...)
  if state.trace then
    api.debug("TRACE:", ...)
  end
end

--- action message
--- @param actor Entity
--- @param ... any
M.action = function(actor, ...)
  if actor.type == "player" then
    M.notify(actor.name, ...)
  else
    M.trace(actor.name, ...)
  end
end

return M
