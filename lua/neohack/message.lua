local state = require("neohack.state")
local api = require("neohack.api")
local utils = require("neohack.utils")

local M = {}

M.notify_lines = function(...)
  api.notify(...)
end

--- Show the user a message
---@param ... any lines
M.notify = function(...)
  api.notify(utils.concatenate_strings(...))
end

--- for dev
---@param ... any string parts
M.debug = function(...)
  if state.debug then
    local msg = { ... }
    table.insert(msg, 1, "DEBUG:")
    api.debug(utils.concatenate_strings(unpack(msg)))
  end
end

--- trace game behaviour
---@param ... any string parts
M.trace = function(...)
  if state.trace then
    api.debug(utils.concatenate_strings("TRACE:", ...))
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
