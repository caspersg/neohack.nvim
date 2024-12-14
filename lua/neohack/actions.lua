local M = {
  leader_key = nil,
}

local player = require("neohack.player")
local message = require("neohack.message")

---comment
M.inventory = function()
  message.notify(player.show_inventory())
end

---comment
---@param bufnr number
M.setup = function(bufnr)
  -- TODO: this doesn't work well
  -- M.remove_keymaps(bufnr)
  vim.keymap.set("n", M.leader_key .. "i", M.inventory, {
    buffer = bufnr,
    desc = "inventory",
  })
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

return M
