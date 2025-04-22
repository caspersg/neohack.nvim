local message = require("neohack.message")
local utils = require("neohack.utils")

---@class FAction
---@field action function

---@class Menu
---@field submenu function():table<string, Menu|FAction>

local M = {
  sneaking = false,

  ---@type table<string, Menu|FAction>
  in_menu = nil,
  ---@type  string[]
  pending_keys = {},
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

---@return string
M.get_mode = function()
  return M.sneaking and "sneaking" or "walking"
end

---@param action function
---@return function():Menu
M.show_direction = function(action)
  return function()
    M.show_menu_message({ "h-left j-down k-up l-right" })
    return {
      h = { action = action },
      j = { action = action },
      k = { action = action },
      l = { action = action },
    }
  end
end

---@param next Menu|FAction
---@param with_self boolean
---@return function():Menu
M.show_inventory = function(next, with_self)
  return function()
    local inventory = state.player.inventory.items
    local result = ""
    local keys = {}
    for index, item in ipairs(inventory) do
      result = result .. index .. "-" .. item.name .. " "
      keys[tostring(index)] = next
    end
    if with_self then
      keys["0"] = next
      M.show_menu_message({ "0-self " .. result })
    else
      M.show_menu_message({ result })
    end
    return keys
  end
end

---@param action function
---@return function():Menu
M.two_inventory = function(action)
  return function()
    local value = {
      submenu = M.show_inventory({ action = action }, false),
    }
    local inventory = state.player.inventory.items
    local result = ""
    local keys = {}
    for index, item in ipairs(inventory) do
      result = result .. index .. "-" .. item.name .. " "
      keys[tostring(index)] = value
    end
    M.show_menu_message({ result })
    return keys
  end
end

---@return function():Menu
M.wear = function()
  local submenu = function()
    local value = {
      action = actions.actions.wear,
    }
    local result = ""
    local keys = {}
    for slot_name, slot_key in pairs(state.slot_types) do
      result = result .. slot_key .. "-" .. slot_name .. " "
      keys[slot_key] = value
    end
    M.show_menu_message({ result })
    return keys
  end
  return M.show_inventory({ submenu = submenu }, false)
end

local main_menu = function()
  M.show_menu_message({
    "?-help i-inventory w-wear k-kick f-fuse r-rename l-look p-pilfer P-pick e-eat d-drop s-say R-rest",
  })

  return {
    ["?"] = { action = actions.actions.help },
    i = { action = actions.actions.inventory },

    k = { submenu = M.show_direction(actions.actions.kick) },
    P = { submenu = M.show_direction(actions.actions.pick) },

    l = { submenu = M.show_inventory({ action = actions.actions.look }, true) },
    p = { submenu = M.show_inventory({ action = actions.actions.pilfer }, false) },
    e = { submenu = M.show_inventory({ action = actions.actions.eat }, false) },
    d = { submenu = M.show_inventory({ action = actions.actions.drop }, false) },

    -- TODO: multi nested menus
    w = { submenu = M.wear() },
    f = { submenu = M.two_inventory(actions.actions.fuse) },

    -- TODO: free text
    s = { action = actions.actions.say },
    R = { action = actions.actions.rest },
    -- TODO: prompts
    -- r = actions.prompt_rename_to,
  }
end

local function handle_menu(key)
  table.insert(M.pending_keys, key)
  message.debug("handle_menu", "key", key, "in_menu", M.in_menu, "pending_keys", M.pending_keys)
  local selected = M.in_menu.submenu[key]
  if selected == nil then
    message.notify("invalid option '" .. key .. "'")
    M.exit_menu()
    return
  end
  if selected.submenu then
    M.in_menu = {
      -- execute now to show the menu
      submenu = selected.submenu(),
    }
  elseif #M.pending_keys == 3 then
    message.debug("action", "o", M.pending_keys[2], "t", M.pending_keys[3])
    selected.action({ object = M.pending_keys[2], target = M.pending_keys[3] })
    M.exit_menu()
  else
    message.debug("action", "key", M.pending_keys[2])
    selected.action({ object = M.pending_keys[2] })
    M.exit_menu()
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
  elseif M.in_menu and key == "escape" then
    M.exit_menu()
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
    M.in_menu = { submenu = main_menu() }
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

M.exit_menu = function()
  M.in_menu = nil
  M.pending_keys = {}
  love_render.write_messages(love_render.messages)
end

return M
