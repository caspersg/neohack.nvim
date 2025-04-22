local message = require("neohack.message")
local state = require("neohack.state")
local actions = require("neohack.actions")
local vikeys = require("neohack.love2d.vikeys")
local love_render = require("neohack.love2d.render")
local utils = require("neohack.utils")

---@class OldAction
---@field action function

---@class OldMenu
---@field submenu function():table<string, OldMenu|Oldaction>

---@class Key
---@field action fun():boolean | nil
---@field menu nil|fun():table<string,Key>

local M = {
  sneaking = false,

  ---@type table<string, OldMenu|OldAction>
  in_menu = nil,
  ---@type  string[]
  pending_keys = {},
}

---comment
---@return boolean
M.in_sneak_move = function()
  return M.sneaking
end

---@return string
M.get_mode = function()
  return M.sneaking and "sneaking" or "walking"
end

M.show_direction = function()
  M.show_menu_message({ "h-left j-down k-up l-right" })
  return false
end

local function single(action, param)
  return function()
    action({ object = param })
    return true
  end
end

---@param action function
---@return function():table<string,Key>
M.direction_menu = function(action)
  return function()
    return {
      h = { action = single(action, "h") },
      j = { action = single(action, "j") },
      k = { action = single(action, "k") },
      l = { action = single(action, "l") },
    }
  end
end

---@param next OldMenu|OldAction
---@param with_self boolean
---@return function():OldMenu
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
---@return function():OldMenu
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

---@return function():OldMenu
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

M.show_menu = function()
  M.show_menu_message({
    "?-help i-inventory w-wear k-kick f-fuse r-rename l-look p-pilfer P-pick e-eat d-drop s-say R-rest",
  })
  return false
end

local main_menu = function()
  return {
    ["?"] = { action = actions.actions.help },
    i = { action = actions.actions.inventory },

    k = { action = M.show_direction, menu = M.direction_menu(actions.actions.kick) },
    P = { M.show_direction, menu = M.direction_menu(actions.actions.pick) },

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

---@type table<string,Key>
M.keys = {
  h = { action = vikeys.h },
  j = { action = vikeys.j },
  k = { action = vikeys.k },
  l = { action = vikeys.l },
  x = { action = vikeys.x },
  w = { action = vikeys.w },
  b = { action = vikeys.b },
  [" "] = { action = M.show_menu, menu = main_menu },
}

--- Handle keys pressed
--- For each key, work through the set of menus and execute the last action
--- So each action was executed only when the key was pressed
---@return boolean if action should trigger an update
M.handle_keys = function()
  local keys = M.keys
  local key = nil
  -- find the deepest key
  for index, pressed in ipairs(M.pending_keys) do
    key = keys[pressed]
    if key then
      -- step into inner menu
      if key.menu then
        keys = key.menu()
      else
        if index ~= #M.pending_keys then
          message.debug(
            "missing menu",
            "key",
            pressed,
            "index",
            index,
            "pending_keys",
            utils.concatenate_strings(M.pending_keys)
          )
        end
        -- break -- no submenus so done
      end
    else
      message.debug("other key '" .. pressed .. "'")
      M.exit_menu()
      return false
    end
  end

  -- execute action for last key
  local update = key.action()
  if key.menu == nil then
    M.exit_menu()
  end
  return update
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
  table.insert(M.pending_keys, key)
  message.debug("handle_menu", "key '" .. key .. "'", "pending_keys", utils.concatenate_strings(M.pending_keys))
  return M.handle_keys()

  -- if M.in_menu then
  --   handle_menu(key)
  --   return false
  -- end
  --
  -- if handle_movement(key) then
  --   return true
  -- elseif key == " " then
  --   M.in_menu = { submenu = main_menu() }
  --   return false
  -- else
  --   message.debug("other key '" .. key .. "'")
  --   return false
  -- end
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

M.prompt = function(prompt)
  -- TODO: make this work for rename
end

M.dynamic_keymaps = function()
  -- nothing to setup for love2d
end

return M
