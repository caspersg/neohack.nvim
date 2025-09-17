---@class Class
---@field new function
---@field extend function
---@field init function
---@field super table
local Class = {}

function Class:new(...)
    local t = setmetatable({}, self)
    t:init(...)
    return t
end

function Class:extend(name, t)
    t = t or {}
    t.__index = t
    t.super = self
    t.__name = name
    return setmetatable(t, { __call = self.new, __index = self })
end

function Class:init() end

return Class
