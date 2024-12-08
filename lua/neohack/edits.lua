local M = {}

local player = require("neohack.player")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")

M.handle_insert = function()
  -- using inventory happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local char = line:sub(col, col)
  if char ~= defs.floor then
    local dropped = player.drop_item(char)
    if not dropped then
      -- not in inventory so overwrite it
      -- so force undo the entire change
      -- vim.api.nvim_input("<Esc>u") ends up eating the item
      -- vim.cmd("undo") -- activates cmp
      vim.cmd("normal! u")
      vim.cmd("normal! a") -- stay in insert
      print("Don't have a " .. char)
    end
  end
end

M.handle_changed = function()
  -- happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  local deleted_chars = vim.fn.getreg('"')
  if #deleted_chars > 0 then
    print("Deleted characters: '" .. deleted_chars .. "'")
    local all_items = true
    for i = 1, #deleted_chars do
      local char = deleted_chars:sub(i, i)
      if
        not defs.item_defs[char]
        and char ~= defs.floor
        and char ~= defs.player_corpse
        and char ~= defs.enemy_corpse
      then
        all_items = false
      end
    end
    if not all_items then
      vim.cmd("normal! u")
      print("Can't pickup non items '" .. deleted_chars .. "'")
    else
      -- local row, col = buffer.get_under_cursor()
      local row, col = unpack(vim.api.nvim_win_get_cursor(0))
      for i = 1, #deleted_chars do
        local char = deleted_chars:sub(i, i)
        local item = defs.item_defs[char]
        if char == defs.player_corpse then
          player.hit_player_corpse(row, col)
        elseif char == defs.enemy_corpse then
          player.hit_enemy_corpse(row, col)
        elseif item then
          player.hit_item(row, col, item)
        end
        -- fill in the deleted column
        -- buffer.insert_char_at(row, col, defs.floor)
      end
      -- TODO: insert floor and fix doubling of enemies
      -- local line = vim.api.nvim_get_current_line()
      -- local new_line = line:sub(1, col) .. string.rep(defs.floor, #deleted_chars) .. line:sub(col + 1)
      -- vim.api.nvim_set_current_line(new_line)
    end
  end
  vim.fn.setreg('"', "")
end

return M
