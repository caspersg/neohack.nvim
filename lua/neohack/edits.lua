local M = {}

local player = require("neohack.player")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local message = require("neohack.message")

M.handle_insert = function(char)
  -- using inventory happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  -- local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  -- local line = vim.api.nvim_get_current_line()
  -- local char = line:sub(col, col)
  if char ~= defs.floor then
    local dropped = player.drop_item(char)
    if not dropped then
      -- undo the insert
      vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<BS>", true, false, true), "n", true)
      -- not in inventory so overwrite it
      -- so force undo the entire change
      -- vim.api.nvim_input("<Esc>u") ends up eating the item
      -- vim.cmd("undo") -- activates cmp
      -- vim.cmd("normal! u")
      -- -- local backspace_key = vim.api.nvim_replace_termcodes("<BS>", true, false, true)
      -- -- vim.api.nvim_feedkeys(backspace_key, "i", true)
      -- vim.cmd("normal! a") -- stay in insert
      message.notify("Don't have a " .. char)
    end
  end

  -- only allow insertion of one char at a time for now
  -- vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<ESC>", true, false, true), "i", true)
end

M.handle_changed = function()
  -- happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  -- otherwise changed event gets triggered
  local deleted_chars = vim.fn.getreg('"')
  if #deleted_chars > 0 then
    -- message.notify("Deleted characters: '" .. deleted_chars .. "'")
    local all_items = true
    for i = 1, #deleted_chars do
      local char = deleted_chars:sub(i, i)
      if player.can_pickup(char) then
        all_items = false
      end
    end
    if not all_items then
      vim.cmd("normal! u")
      message.notify("Can't pickup non items '" .. deleted_chars .. "'")
    else
      local row, col = buffer.get_under_cursor()
      -- local row, col = unpack(vim.api.nvim_win_get_cursor(0))
      for i = 1, #deleted_chars do
        local char = deleted_chars:sub(i, i)
        player.pickup(row, col, char)
        -- fill in the deleted column in the next frame
        -- message.notify("replace pickup " .. col + i - 1)
        buffer.replace_char_at(row, col + i - 1, defs.floor)
      end
      -- in the real buffer too, otherwise it only updates on the next tick
      local line = vim.api.nvim_get_current_line()
      local new_line = line:sub(1, col) .. string.rep(defs.floor, #deleted_chars) .. line:sub(col + #deleted_chars - 1)
      vim.api.nvim_set_current_line(new_line)
    end
  end
  vim.fn.setreg('"', "")
end

return M
