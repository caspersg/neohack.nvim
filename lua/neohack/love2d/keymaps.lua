local M = {}

local love_cursor = require("neohack.love2d.cursor")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local api = require("neohack.api")
local actions = require("neohack.actions")

M.dynamic_keymaps = function() end

---comment
---@return boolean
M.in_sneak_move = function()
  return false
end

M.in_menu = false

---comment
---@param key any
---@return boolean if key should trigger an update
M.keypress = function(key)
  if M.in_menu then
    api.debug("in menu")
    if key == "i" then
      api.debug("inventory")
      actions.actions.inventory()
    else
      api.debug("invalid menu '" .. key .. "'")
    end
    M.in_menu = false
    return false
  end

  if key == "j" then
    love_cursor.move(1, 0)
  elseif key == "k" then
    love_cursor.move(-1, 0)
  elseif key == "h" then
    love_cursor.move(0, -1)
  elseif key == "l" then
    love_cursor.move(0, 1)
  elseif key == "x" then
    local row, col = love_cursor.get()
    local entity = buffer.get_entity_at_pos(row, col, true)
    api.debug("try pickup", entity.name)
    if state.player.inventory:can_pickup(entity) then
      state.player.inventory:pickup_off_floor(entity)
    end
  elseif key == "space" then
    api.notify("i=inventory")
    M.in_menu = true
    return false
  else
    api.debug("other key '" .. key .. "'")
  end
  return true
end

return M
