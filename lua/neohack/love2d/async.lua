local api = require("neohack.api")

---@class DelayedFunc
---@field func fun() function to be executed
---@field execTime float The time when the function should be executed in seconds (float though)

local M = {
  ---@type DelayedFunc[]
  delayedFuncs = {},
}

---@return integer time in milliseconds
M.get_time = function()
  return love.timer.getTime() * 1000
end

M.later = function(callback)
  M.defer(callback, 200)
end

M.defer = function(callback, timeout_ms)
  table.insert(M.delayedFuncs, {
    func = callback,
    execTime = love.timer.getTime() + (timeout_ms / 1000),
  })
end

M.on_update = function()
  local currentTime = love.timer.getTime()
  for i = #M.delayedFuncs, 1, -1 do
    local delayed = M.delayedFuncs[i]
    -- api.debug("async", currentTime, delayed.execTime)
    if currentTime >= delayed.execTime then
      -- api.debug("async >=", currentTime, delayed.execTime)
      delayed.func()
      table.remove(M.delayedFuncs, i)
    end
  end
end

return M
