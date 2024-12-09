local M = {
  leader_key = nil,
}
local player = require("neohack.player")
local message = require("neohack.message")

M.inventory = function()
  message.notify(player.show_inventory())
end

M.setup = function(bufnr)
  vim.keymap.set("n", M.leader_key .. "i", M.inventory, {
    buffer = bufnr,
    desc = "inventory",
  })
end

return M
