local M = {}

local love_cursor = require("neohack.love2d.cursor")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local api = require("neohack.api")
local actions = require("neohack.actions")
local vikeys = require("neohack.love2d.vikeys")

M.dynamic_keymaps = function() end

---comment
---@return boolean
M.in_sneak_move = function()
  return false
end

M.in_menu = false

local menu = {
  i = actions.actions.inventory,
  ["?"] = actions.actions.help,
  w = actions.actions.wear,
  -- TODO: nested menus
  k = actions.actions.kick,
  f = actions.actions.fuse,
  -- TODO: prompts
  -- r = actions.prompt_rename_to,

  l = actions.actions.look,

  p = actions.actions.pilfer,
  e = actions.actions.eat,
  d = actions.actions.drop,
  -- TODO: free text
  s = actions.actions.say,
  R = actions.actions.rest,
}

--TODO: show menu in a hover, rather than inside messages
local show_menu = function()
  local help = "?-help i-inventory w-wear k-kick f-fuse r-rename l-look p-pilfer e-eat d-drop s-say R-rest"
  api.notify(help)
end

---comment
---@param key any
---@return boolean if key should trigger an update
M.keypress = function(key)
  if M.in_menu then
    local action = menu[key]
    if action then
      action()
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
  elseif key == "w" then
    local row, col = api.cursor.get()
    local new_row, new_col = vikeys.word(row, col)
    if new_row and new_col then
      api.cursor.set(new_row, new_col)
    end
  elseif key == "b" then
    local row, col = api.cursor.get()
    local new_row, new_col = vikeys.back_word(row, col)
    if new_row and new_col then
      api.cursor.set(new_row, new_col)
    end
  elseif key == " " then
    show_menu()
    M.in_menu = true
    return false
  else
    api.debug("other key '" .. key .. "'")
  end
  return true
end

return M
