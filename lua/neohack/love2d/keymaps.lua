local message = require("neohack.message")
local M = {
  sneaking = false,

  in_menu = nil,
}

local love_cursor = require("neohack.love2d.cursor")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local api = require("neohack.api")
local actions = require("neohack.actions")
local vikeys = require("neohack.love2d.vikeys")
local love_render = require("neohack.love2d.render")

M.prompt = function(prompt)
  -- TODO: make this work for rename
end

M.dynamic_keymaps = function()
  -- nothing to setup for love2d
end

---comment
---@return boolean
M.in_sneak_move = function()
  return M.sneaking
end

M.show_direction = function()
  M.show_menu_message({ "h-left j-down k-up l-right" })
end

M.show_inventory = function()
  local inventory = state.player.inventory.items
  local result = ""
  for index, item in ipairs(inventory) do
    result = result .. index .. "=" .. item.name .. " "
  end
  M.show_menu_message({ "0=self " .. result })
end

local main_menu = {
  ["?"] = actions.actions.help,
  i = actions.actions.inventory,

  k = { M.show_direction, actions.actions.kick },
  P = { M.show_direction, actions.actions.pick },

  l = { M.show_inventory, actions.actions.look },
  p = { M.show_inventory, actions.actions.pilfer },
  e = { M.show_inventory, actions.actions.eat },
  d = { M.show_inventory, actions.actions.drop },

  -- TODO: multi nested menus
  w = { M.show_inventory, actions.actions.wear },
  f = { M.show_inventory, actions.actions.fuse },

  -- TODO: free text
  s = actions.actions.say,
  R = actions.actions.rest,
  -- TODO: prompts
  -- r = actions.prompt_rename_to,
}

--TODO: show menu in a hover, rather than inside messages
local show_menu = function()
  M.show_menu_message({
    "?-help i-inventory w-wear k-kick f-fuse r-rename l-look p-pilfer P-pick e-eat d-drop s-say R-rest",
  })
end

local function handle_menu(key)
  message.debug("in_menu", M.in_menu, "key", key)
  for inner_key, value in pairs(main_menu) do
    if M.in_menu == inner_key then
      value[2]({ object = key })
      M.in_menu = nil
      return
    end
  end
  local action = main_menu[key]
  if type(action) == "table" then
    action[1]()
    M.in_menu = key
  elseif action then
    action()
    M.in_menu = nil
  else
    message.debug("invalid menu '" .. key .. "'")
    M.in_menu = nil
  end
end

--- handle a movement key
---@param key string
---@return boolean if key was a movement
local function handle_movement(key)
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
    message.debug("try pickup", entity.name)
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
  else
    return false
  end
  return true
end

--- For special keys
---@param key any
M.keypressed = function(key)
  if key == "v" or key == "V" then
    M.sneaking = true
  elseif M.sneaking and key == "escape" then
    M.sneaking = false
  end
end

---comment
---@param key any
---@return boolean if key should trigger an update
M.textinput = function(key)
  if M.in_menu then
    handle_menu(key)
    return false
  end

  if handle_movement(key) then
    return true
  elseif key == " " then
    show_menu()
    M.in_menu = key
    return false
  else
    message.debug("other key '" .. key .. "'")
  end
  return true
end

---@param menu string[]
M.show_menu_message = function(menu)
  love_render.write_menu(menu)
end

return M
