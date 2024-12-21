local M = {
  leader_key = nil,
}

local player = require("neohack.player")
local message = require("neohack.message")
local event = require("neohack.event")
local buffer = require("neohack.buffer")
local state = require("neohack.state")

---comment
M.inventory = function()
  message.notify("Level " .. state.current_level .. " " .. player.show_inventory())
end

---comment
M.wield = function()
  local char = M.prompt_one("Wield what? You have " .. player.get_inventory_item_chars() .. ": ")
  if char then
    player.wield(char)
  end
end

---comment
M.kick = function()
  local direction = M.prompt_one("Kick direction? hjkl" .. ": ")
  if direction then
    event.kick(direction)
    buffer.write_buf(state.current_bufnr)
  end
end

---comment
M.fuse = function()
  local chars = M.prompt("Fuse what? You have " .. player.get_inventory_item_chars() .. ": ")
  if chars then
    player.fuse(M.split_string(chars))
  end
end

---comment
M.look = function()
  local chars = M.prompt("Look at what? You have " .. player.get_inventory_item_chars() .. ": ")
  if chars then
    player.look(M.split_string(chars))
  end
end

---comment
M.eat = function()
  local chars = M.prompt("Eat what? You have " .. player.get_inventory_item_chars() .. ": ")
  if chars then
    player.eat(M.split_string(chars))
  end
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
      .. "i to show inventory, w to wield, k to kick, f to fuse, l to look, e to eat, ? for help"
  )
end

---comment
---@param bufnr number
M.setup = function(bufnr)
  -- TODO: this doesn't work well do something to clean up other keymaps
  -- M.remove_keymaps(bufnr)

  local function map(key, func, desc)
    vim.keymap.set("n", M.leader_key .. key, func, { buffer = bufnr, desc = desc })
  end

  map("i", M.inventory, "inventory")
  map("w", M.wield, "wield")
  map("k", M.kick, "kick")
  map("f", M.fuse, "fuse")
  map("l", M.look, "look")
  map("e", M.eat, "eat")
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

---comment
---@param prompt string
---@return string
M.prompt = function(prompt)
  local result
  vim.ui.input({ prompt = prompt }, function(input)
    result = input
  end)
  return result
end

M.prompt_one = function(prompt)
  local result = M.prompt(prompt)
  if result and #result ~= 1 then
    message.notify("1 only")
    return nil
  end
  return result
end

---comment
---@param str string
---@return string[]
M.split_string = function(str)
  local chars = {}
  for char in str:gmatch(".") do
    table.insert(chars, char)
  end
  return chars
end

return M
