local M = {
  leader_key = nil,
  tick = nil,
}

local player = require("neohack.player")
local message = require("neohack.message")
local event = require("neohack.event")
local state = require("neohack.state")
local utils = require("neohack.utils")

M.actions = {
  ---comment
  inventory = function()
    message.notify("Level " .. state.current_level .. " " .. player.show_inventory())
  end,

  ---comment
  kick = function(words)
    event.kick(words[1])
    M.tick()
  end,

  ---comment
  wear = function(words)
    local slot = table.remove(words, 1)
    local index = utils.string_to_int(words[1])
    if index then
      --- TODO: actions take indexes, which is weird to insert
      player.wear(slot, index)
    end
  end,

  ---comment
  fuse = function(words)
    player.fuse(utils.strings_to_ints(words))
    M.tick()
  end,

  ---comment
  look = function(words)
    player.look(utils.strings_to_ints(words))
  end,

  ---comment
  eat = function(words)
    player.eat(utils.strings_to_ints(words))
    M.tick()
  end,

  ---comment
  drop = function(words)
    player.drop(utils.strings_to_ints(words))
    M.tick()
  end,

  ---comment
  say = function(words)
    event.say(words)
    M.tick()
  end,

  ---comment
  wait = function(words)
    local count = utils.string_to_int(words[1])
    if count then
      message.notify("Waiting " .. count .. " turns")
      for _ = 1, count do
        M.tick()
      end
    end
  end,

  ---comment
  help = function()
    message.notify(
      ":EndGame to quit.\n"
        .. ":StartGame to restart.\n"
        .. "Move cursor in normal mode to move and attack. "
        .. "Visual mode to sneak. "
        .. "Delete to pickup items. "
        .. "Insert to drop items. \n"
        .. "Actions start with '"
        .. M.leader_key
        .. "' "
        .. "Actions: "
        .. "i to show inventory, w to wear, k to kick, f to fuse, l to look, e to eat, s to say, d to drop, <space> to wait, ? for help"
    )
  end,
}

---Insert the action command
---@param action_string string
M.insert_action = function(action_string)
  vim.cmd("normal! i" .. action_string)
end

---comment
M.prompt_kick = function()
  local direction = M.prompt_one_char("Kick direction? hjkl")
  if direction then
    M.insert_action("kick " .. direction)
    -- M.actions.kick({ direction })
  end
end

---comment
M.prompt_wear = function()
  local slot = M.prompt_one_char("Wear on? h:head r:right hand l:left hand b:body f:feet")
  if slot then
    message.notify("You have:\n0:nothing\n" .. player.get_inventory_item_with_index())
    vim.defer_fn(function()
      local index_str = M.prompt_one_word("Wear what?")
      if index_str then
        M.insert_action("wear " .. slot .. " " .. index_str)
        -- M.actions.wear({ slot, index_str })
      end
    end, 50)
  end
end

---comment
M.prompt_fuse = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Fuse what?")
    if index then
      M.insert_action("fuse " .. index)
      -- M.actions.fuse(utils.split_words(index))
    end
  end, 50)
end

---comment
M.prompt_look = function()
  message.notify("You have:\n0:self\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Look at what?")
    if index then
      M.insert_action("look " .. index)
      -- M.actions.look(utils.split_words(index))
    end
  end, 50)
end

---comment
M.prompt_eat = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Eat what?")
    if index then
      M.insert_action("eat " .. index)
      -- M.actions.eat(utils.split_words(index))
    end
  end, 50)
end

---comment
M.prompt_drop = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Drop what?")
    if index then
      M.insert_action("drop " .. index)
      -- M.actions.drop(utils.split_words(index))
    end
  end, 50)
end

---comment
M.prompt_say = function()
  vim.defer_fn(function()
    local words = M.prompt("Say what?")
    if words then
      M.insert_action("say " .. words)
      -- M.actions.say(utils.split_words(words))
    end
  end, 50)
end

---comment
M.prompt_wait = function()
  vim.defer_fn(function()
    local str = M.prompt_one_word("Wait how long?")
    if str then
      M.insert_action("wait " .. str)
      -- M.actions.wait({ str })
    end
  end, 50)
end

---parse a string into performing an action
---@param inserted_chars string
M.parse_action = function(inserted_chars)
  local words = utils.split_words(inserted_chars)
  if words == nil or #words == 0 then
    return
  end
  local action_name = table.remove(words, 1)
  local action = M.actions[action_name]
  if action == nil then
    message.notify("Don't know how to " .. action_name .. " " .. table.concat(words, " "))
  else
    action(words)
  end
end

---comment
---@param bufnr number
---@param tick function
M.setup = function(bufnr, tick)
  -- TODO: this doesn't work well do something to clean up other keymaps
  -- M.remove_keymaps(bufnr)

  M.tick = tick
  local function map(key, func, desc)
    vim.keymap.set("n", M.leader_key .. key, func, { buffer = bufnr, desc = desc })
  end

  map("?", function()
    M.insert_action("help")
  end, "help")
  map("i", function()
    M.insert_action("inventory")
  end, "inventory")
  map("w", M.prompt_wear, "wear")
  map("k", M.prompt_kick, "kick")
  map("f", M.prompt_fuse, "fuse")
  map("l", M.prompt_look, "look")
  map("e", M.prompt_eat, "eat")
  map("d", M.prompt_drop, "drop")
  map("s", M.prompt_say, "say")
  map(" ", M.prompt_wait, "wait")
end

---remove all existing keymaps for the leader
---@param bufnr number
M.remove_keymaps = function(bufnr)
  local global_keymaps = vim.api.nvim_get_keymap("n")
  for _, keymap in ipairs(global_keymaps) do
    if keymap.lhs:sub(1, 1) == M.leader_key then
      --      vim.api.nvim_del_keymap("n", keymap.lhs)
      vim.api.nvim_buf_set_keymap(bufnr, "n", keymap.lhs, "<Nop>", { noremap = true, silent = true })
    end
  end
  local buffer_keymaps = vim.api.nvim_buf_get_keymap(bufnr, "n")
  for _, keymap in ipairs(buffer_keymaps) do
    if keymap.lhs:sub(1, 1) == M.leader_key then
      vim.api.nvim_del_keymap("n", keymap.lhs)
    end
  end
end

M.prompt_one_char = function(prompt)
  local result = M.prompt(prompt)
  if result and #result ~= 1 then
    message.notify("1 only")
    return nil
  end
  return result
end

---comment
---@param prompt string
---@return string|nil
M.prompt_one_word = function(prompt)
  local words = utils.split_words(M.prompt(prompt))
  if words then
    if #words ~= 1 then
      message.notify("1 only")
      return nil
    else
      return words[1]
    end
  end
  return nil
end

---comment
---@param prompt string
---@return string
M.prompt = function(prompt)
  local result
  vim.ui.input({ prompt = prompt .. " " }, function(input)
    result = input
  end)
  return result
end

return M
