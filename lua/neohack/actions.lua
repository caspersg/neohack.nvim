local M = {
  leader_key = nil,
  tick = nil,
}

local player = require("neohack.player")
local message = require("neohack.message")
local event = require("neohack.event")
local state = require("neohack.state")
local utils = require("neohack.utils")

---comment
M.inventory = function()
  message.notify("Level " .. state.current_level .. " " .. player.show_inventory())
end

---comment
M.kick = function()
  local direction = M.prompt_one_char("Kick direction? hjkl")
  if direction then
    event.kick(direction)
    M.tick()
  end
end

---comment
M.wear = function()
  local slot = M.prompt_one_char("Wear on? h:head r:right hand l:left hand b:body f:feet")
  if slot then
    message.notify("You have:\n0:nothing\n" .. player.get_inventory_item_with_index())
    vim.defer_fn(function()
      local index_str = M.prompt_one_word("Wear what?")
      if index_str then
        local index = utils.string_to_int(index_str)
        if index then
          player.wear(slot, index)
        end
      end
    end, 50)
  end
end

---comment
M.fuse = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Fuse what?")
    if index then
      player.fuse(utils.strings_to_ints(index))
      M.tick()
    end
  end, 50)
end

---comment
M.look = function()
  message.notify("You have:\n0:self\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Look at what?")
    if index then
      player.look(utils.strings_to_ints(index))
    end
  end, 50)
end

---comment
M.eat = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Eat what?")
    if index then
      player.eat(utils.strings_to_ints(index))
      M.tick()
    end
  end, 50)
end

---comment
M.drop = function()
  message.notify("You have:\n" .. player.get_inventory_item_with_index())
  vim.defer_fn(function()
    local index = M.prompt("Drop what?")
    if index then
      player.drop(utils.strings_to_ints(index))
      M.tick()
    end
  end, 50)
end

---comment
M.say = function()
  vim.defer_fn(function()
    local words = M.prompt("Say what?")
    if words then
      event.say(words)
      M.tick()
    end
  end, 50)
end

---comment
M.wait = function()
  vim.defer_fn(function()
    local str = M.prompt_one_word("Wait how long?")
    if str then
      local count = utils.string_to_int(str)
      if count then
        for _ = 1, count do
          M.tick()
        end
      end
    end
  end, 50)
end

---comment
M.help = function()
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

  map("i", M.inventory, "inventory")
  map("w", M.wear, "wear")
  map("k", M.kick, "kick")
  map("f", M.fuse, "fuse")
  map("l", M.look, "look")
  map("e", M.eat, "eat")
  map("d", M.drop, "drop")
  map("s", M.say, "say")
  map(" ", M.wait, "wait")
  map("?", M.help, "help")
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
