local M = {}

local player = require("neohack.player")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local message = require("neohack.message")
local map = require("neohack.map")
local state = require("neohack.state")

---comment
---@param char string
M.handle_insert = function(char)
  -- using inventory happens outside the tick
  -- message.notify("handle_insert '" .. char .. "'")

  local row, col = buffer.get_under_cursor()
  if char ~= defs.floor.char then
    local entity = player.retrieve_item_char(char)
    if not entity then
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
    else
      buffer.insert_entity_at_cell(row, col, entity)
    end
  else
    -- you can always drop some floor??
    buffer.insert_entity_at_cell(row, col, defs.new_floor(row, col))
  end
end

---comment
M.handle_changed = function()
  -- happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  -- otherwise changed event gets triggered
  local deleted_chars = vim.fn.getreg('"')
  -- message.notify("handle_changed '" .. deleted_chars .. "'")
  -- this could be deleted chars, or changed chars after an insert

  if #deleted_chars > 0 then
    -- message.notify("Deleted characters: '" .. deleted_chars .. "'")
    -- ---@type Entity[]
    local deleted_entities = state.deleted
    local deleted_e = ""
    for _, entity in ipairs(deleted_entities) do
      -- message.notify("Deleted entity: '" .. vim.inspect(entity) .. "'")
      deleted_e = deleted_e .. entity.char
    end
    -- message.notify("Deleted entities: '" .. deleted_e .. "'")

    ---@type Entity[]
    local entities = {}
    local all_items = true
    for i = 1, #deleted_chars do
      local char = deleted_chars:sub(i, i)
      local found = false
      for _, entity in ipairs(deleted_entities) do
        if entity.char == char then
          found = true
          if not player.can_pickup(entity) then
            all_items = false
          else
            table.insert(entities, entity)
          end
        end
      end
      if not found and char ~= defs.floor then
        -- error("not found " .. char .. " " .. vim.inspect(deleted_entities))
        all_items = false
      end
    end
    if not all_items then
      vim.cmd("normal! u")
      message.notify("Can't pickup non items '" .. deleted_chars .. "'")
    else
      -- -- deleted not always under cursor
      -- -- handles changes on one line
      -- -- TODO: handle changes on multiple lines
      local line = vim.api.nvim_get_current_line()
      local startCol, endCol = line:find(deleted_chars, 1, true)

      local row = buffer.get_under_cursor()
      if startCol and endCol then
        for col = startCol, endCol do
          local entity = buffer.get_entity_at_pos(row, col)
          if entity then
            player.pickup(entity)
            -- fill in the deleted column in the next frame
            -- message.notify("replace pickup " .. i)
          end
          buffer.set_entity_at_cell(row, col, defs.new_floor(row, col))
        end
      end
      -- in the real buffer too, otherwise it only updates on the next tick
      local new_line = line:sub(1, startCol) .. string.rep(defs.floor.char, #deleted_chars) .. line:sub(endCol or #line)
      vim.api.nvim_set_current_line(new_line)
    end
  end
  vim.fn.setreg('"', "")
  state.deleted = {}
end

---comment
M.handle_yanked = function()
  local yanked_chars = vim.fn.getreg('"')
  -- message.notify("handle_yanked '" .. yanked_chars .. "'")

  local seen = {}
  for i = 1, #yanked_chars do
    local char = yanked_chars:sub(i, i)
    local item_def = defs.item_defs[char]
    local enemy_def = defs.enemy_defs[char]
    local terrain_def = defs.terrain_defs[char]
    if item_def then
      table.insert(seen, { type = "item", name = item_def.name, char = char })
    elseif enemy_def then
      table.insert(seen, { type = "enemy", name = enemy_def.name, char = char })
    elseif terrain_def then
      table.insert(seen, { type = "terrain", name = terrain_def.name, char = char })
    end
  end
  local msg = {}
  for _, item in ipairs(seen) do
    table.insert(msg, "a " .. item.name)
  end
  message.notify("Seen " .. table.concat(msg, ","))

  -- this blocks the change from seeing
  -- vim.fn.setreg('"', "")
end

return M
