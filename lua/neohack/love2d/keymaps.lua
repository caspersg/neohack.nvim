local message = require("neohack.message")
local state = require("neohack.state")
local actions = require("neohack.actions")
local vikeys = require("neohack.love2d.vikeys")
local love_render = require("neohack.love2d.render")
local utils = require("neohack.utils")

---@class Key either an action or a submenu
---@field name string to show in menu
---@field action nil|fun(string?):boolean
---@field menu nil|fun():table<string,Key>
---@field prompt nil|string if following keys are the prompt input
---@field pending nil|integer number of follow up keys needed for processing

local M = {
  ---@type  string[]
  pending_keys = {},
}

---comment
---@return boolean
M.in_sneak_mode = function()
  return vikeys.get_mode() == "sneaking"
end

M.in_aim_mode = function()
  return vikeys.get_mode() == "aiming"
end

M.in_other_mode = function()
  return vikeys.get_mode() == "other"
end

---@return string
M.get_mode = function()
  return vikeys.get_mode()
end

M.esc = function()
  message.debug("mode " .. vikeys.get_mode())
  if #M.pending_keys > 1 then
    M.exit_menu()
  else
    vikeys.set_walking()
  end
  return false
end

local function single(action)
  return function(object)
    return function()
      action({ object = object })
      return true
    end
  end
end

local function double(action)
  return function(object)
    return function(target)
      return function()
        action({ object = object, target = target })
        return true
      end
    end
  end
end

---@param action function
---@return function():table<string,Key>
M.direction_menu = function(action)
  return function()
    return {
      h = { name = "left", action = action("h") },
      j = { name = "down", action = action("j") },
      k = { name = "up", action = action("k") },
      l = { name = "right", action = action("l") },
    }
  end
end

---@param next fun(key:string):fun():boolean
---@param with_self boolean include 0-self option
---@param without nil|integer exclude an inventory index
---@return function():table<string,Key>
M.show_inventory = function(next, with_self, without)
  return function()
    local menu = {}
    for index, item in ipairs(state.player.inventory.items) do
      if without == nil or without ~= index then
        menu[tostring(index)] = { name = item.name, action = next(tostring(index)) }
      end
    end
    if with_self then
      menu["0"] = { name = "self", action = next("0") }
    end
    return menu
  end
end

---@param next fun(key:string):fun():boolean
---@return function():table<string,Key>
M.two_inventory = function(next)
  return function()
    local menu = {}
    for index, item in ipairs(state.player.inventory.items) do
      menu[tostring(index)] = { name = item.name, menu = M.show_inventory(next(tostring(index)), false, index) }
    end
    return menu
  end
end

---@return function():table<string,Key>
M.wear = function()
  local submenu = function(object)
    return function()
      local keys = {}
      for slot_name, slot_key in pairs(state.slot_types) do
        keys[slot_key] = { name = slot_name, action = double(actions.actions.wear)(object)(slot_key) }
      end
      return keys
    end
  end

  return function()
    local menu = {}
    for index, item in ipairs(state.player.inventory.items) do
      menu[tostring(index)] = { name = item.name, menu = submenu(tostring(index)) }
    end
    return menu
  end
end

---@return function():table<string,Key>
M.rename = function()
  return function()
    local menu = {}
    for index, item in ipairs(state.player.inventory.items) do
      menu[tostring(index)] = { name = item.name, prompt = "new name?", action = M.prompt("rename", index) }
    end
    return menu
  end
end

M.go_menu = function()
  return {
    g = { name = "first line", action = vikeys.gg },
  }
end

M.help = function()
  actions.actions.help()
  M.notify_keys()
end

M.notify_keys = function()
  message.notify(M.render_menu(M.keys))
end

M.main_menu = function()
  return {
    escape = { name = "esc", action = M.esc },
    ["?"] = { name = "help", action = M.help },
    i = { name = "inv", action = actions.actions.inventory },

    k = { name = "kick", menu = M.direction_menu(single(actions.actions.kick)) },
    P = { name = "pick", menu = M.direction_menu(single(actions.actions.pick)) },

    l = { name = "look", menu = M.show_inventory(single(actions.actions.look), true) },
    p = { name = "pilfer", menu = M.show_inventory(single(actions.actions.pilfer), false) },
    e = { name = "eat", menu = M.show_inventory(single(actions.actions.eat), false) },
    d = { name = "drop", menu = M.show_inventory(single(actions.actions.drop), false) },

    w = { name = "wear", menu = M.wear() },
    f = { name = "fuse", menu = M.two_inventory(double(actions.actions.fuse)) },

    s = { name = "say", prompt = "say what?", action = M.prompt("say") },
    r = { name = "rest", action = actions.actions.rest },
    q = { name = "quit", action = M.quit },
    R = { name = "rename", menu = M.rename() },
  }
end

---@type table<string,Key>
M.keys = {
  h = { name = "left", action = vikeys.h },
  j = { name = "down", action = vikeys.j },
  k = { name = "up", action = vikeys.k },
  l = { name = "right", action = vikeys.l },
  x = { name = "pickup", action = vikeys.x },
  w = { name = "word", action = vikeys.w },
  b = { name = "back", action = vikeys.b },
  v = { name = "sneak", action = vikeys.v },
  V = { name = "sneak", action = vikeys.V },
  ["C-v"] = { name = "aim", action = vikeys.C_v },
  f = { name = "find", action = vikeys.f, pending = 1 },
  F = { name = "Find prev", action = vikeys.F, pending = 1 },
  t = { name = "til", action = vikeys.t, pending = 1 },
  T = { name = "til prev", action = vikeys.T, pending = 1 },
  y = { name = "yank", action = vikeys.y },
  ["/"] = { name = "search", prompt = "search for what?", action = vikeys.search },
  ["?"] = { name = "search back", prompt = "search backwards for what?", action = vikeys.back_search },
  g = { name = "go", menu = M.go_menu },
  G = { name = "go last line", action = vikeys.G },
  escape = { name = "esc", action = M.esc },
  [" "] = { name = "actions", menu = M.main_menu },
  [":"] = {
    name = "command",
    menu = function()
      return { q = { name = "quit", action = M.quit } }
    end,
  },
}

---@param menu table<string, Key>
---@return string
M.render_menu = function(menu)
  local result = ""
  for k, v in pairs(menu) do
    if k == " " then
      k = "space"
    end
    result = result .. k .. "-" .. v.name .. " "
  end
  return result
end

--- find the deepest key
---@return Key|nil the key to handle
---@return integer|nil the offset of pending keys to process as an argument
M._find_key = function()
  local keys = M.keys
  local key = nil
  for index, pressed in ipairs(M.pending_keys) do
    key = keys[pressed]
    if key then
      -- step into inner menu
      if key.pending then
        return key, index
      elseif key.prompt then
        -- leave other pending_keys for the prompt
        return key, index
      elseif key.menu then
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
      return nil, nil
    end
  end
  return key, nil
end

--- Handle keys pressed
--- For each key, work through the set of menus and execute the last action
--- So each action was executed only when the key was pressed
---@return boolean if action should trigger an update
M.handle_keys = function()
  local key, following_keys = M._find_key()
  if not key then
    M.exit_menu()
    return false
  end

  if key.pending then
    local pending = table.concat(table.slice(M.pending_keys, following_keys + 1, #M.pending_keys), "")
    if key.pending == pending:len() then
      message.debug("pending '" .. pending .. "'")
      M.exit_menu()
      return key.action(pending)
    else
      message.debug("waiting for pending key")
      return false
    end
  elseif key.prompt then
    if M.pending_keys[#M.pending_keys] == "escape" then
      M.exit_menu()
      return false
    elseif M.pending_keys[#M.pending_keys] == "return" then
      table.remove(M.pending_keys, #M.pending_keys)
      local prompt_keys = table.concat(table.slice(M.pending_keys, following_keys + 1, #M.pending_keys), "")
      message.debug("prompt_keys '" .. prompt_keys .. "'")
      M.exit_menu()
      return key.action(prompt_keys)
    else
      local prompt_keys = table.concat(table.slice(M.pending_keys, following_keys + 1, #M.pending_keys), "")
      M.show_menu_message({ key.prompt, prompt_keys })
    end
    return false
  end

  -- execute action or show menu for last key
  if key.menu then
    local menu = key.menu()
    menu["backspace"] = { name = "back" } -- always allow backspace to go back up the menu
    local result = M.render_menu(menu)
    M.show_menu_message({ result })
  end
  -- allow both action and menu
  if key.action then
    local update = key.action()
    if key.menu == nil then
      M.exit_menu()
    end
    return update
  end
  return false
end

--- For special keys
---@param key any
---@return boolean if key should trigger an update
---@return boolean if paused
M.keypressed = function(key)
  if key == "escape" then
    return M.textinput(key)
  elseif key == "return" then
    return M.textinput(key)
  elseif key == "backspace" then
    table.remove(M.pending_keys, #M.pending_keys)
    return M.handle_keys(), M.is_paused()
  elseif love.keyboard.isDown("lctrl") or love.keyboard.isDown("rctrl") then
    return M.textinput("C-" .. key)
  end
end

---comment
---@param key any
---@return boolean if key should trigger an update
---@return boolean if paused
M.textinput = function(key)
  table.insert(M.pending_keys, key)
  message.debug("handle_menu", "key '" .. key .. "'", "pending_keys", utils.to_string(M.pending_keys))
  return M.handle_keys(), M.is_paused()
end

M.is_paused = function()
  return #M.pending_keys >= 1 and M.pending_keys[1] == " "
end

---@param menu string[]
M.show_menu_message = function(menu)
  love_render.set_menu(menu)
end

M.exit_menu = function()
  M.pending_keys = {}
  love_render.set_menu({})
end

---@param action_name string
---@param index nil|integer
M.prompt = function(action_name, index)
  return function(prompt_keys)
    local action, request = nil, nil
    if index then
      action, request = actions.parse_action(action_name .. " " .. tostring(index) .. " " .. prompt_keys)
    else
      action, request = actions.parse_action(action_name .. " " .. prompt_keys)
    end
    if action then
      action(request)
    end
    return false
  end
end

M.dynamic_keymaps = function()
  -- nothing to setup for love2d
end

M.quit = function()
  love.event.quit()
end

return M
