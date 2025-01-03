local M = {}

local Def = require("neohack.def")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local message = require("neohack.message")
local map = require("neohack.map")
local state = require("neohack.state")
local utils = require("neohack.utils")
local chance = require("neohack.chance")
local actions = require("neohack.actions")
local view_buffer = require("neohack.view_buffer")

M.handle_insert_enter = function()
  state.insert_enter_start = vim.api.nvim_win_get_cursor(0)
  -- message.notify("handle_insert_enter " .. vim.inspect(state.insert_enter_start))
end

---comment
M.handle_insert = function()
  -- TODO: this doesn't allow for backspace
  -- with InsertCharPre
  -- local char = vim.api.nvim_get_vvar("char")
  -- state.inserted = state.inserted .. char
  --
  -- This includes special chars for backspace
  -- local dot = vim.fn.getreg(".")
  --
  --TODO: this gets confused if arrow keys are used
  -- with TextChangedI
  local cursor_row, cursor_col = unpack(vim.api.nvim_win_get_cursor(0))

  local lines = vim.api.nvim_buf_get_text(
    state.current_bufnr,
    state.insert_enter_start[1] - 1,
    state.insert_enter_start[2],
    cursor_row - 1,
    cursor_col,
    {}
  )
  state.inserted = lines

  -- message.notify("handle_insert '" .. table.concat(state.inserted, "\n") .. "'")

  -- local row, col = buffer.get_under_cursor()
  -- if char ~= defs.floor.char then
  --   local entity = inventory.retrieve_item_char(char)
  --   if not entity then
  --     -- undo the insert
  --     vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<BS>", true, false, true), "n", true)
  --     -- not in inventory so overwrite it
  --     -- so force undo the entire change
  --     -- vim.api.nvim_input("<Esc>u") ends up eating the item
  --     -- vim.cmd("undo") -- activates cmp
  --     -- vim.cmd("normal! u")
  --     -- -- local backspace_key = vim.api.nvim_replace_termcodes("<BS>", true, false, true)
  --     -- -- vim.api.nvim_feedkeys(backspace_key, "i", true)
  --     -- vim.cmd("normal! a") -- stay in insert
  --   else
  --     buffer.insert_entity_at_cell(row, col, entity)
  --   end
  -- else
  --   -- you can always drop some floor??
  --   buffer.insert_entity_at_cell(row, col, defs.new_floor(row, col))
  -- end
end

M.handle_insert_exit = function()
  local inserted = state.inserted
  state.inserted = {}
  state.insert_enter_start = {}
  if #inserted > 0 then
    -- reset cursor position before performing any action
    state.player:restore_previous_position()

    for _, line in ipairs(inserted) do
      actions.execute_action(line)
    end
  end
end

---comment
M.handle_changed = function()
  -- happens outside the tick
  -- don't use cached buffer, manipulate the buf directly
  -- otherwise changed event gets triggered
  -- TODO: this will still be set after a yank, find a way to avoid that
  local deleted_chars = vim.fn.getreg('"')
  -- message.notify("handle_changed '" .. deleted_chars .. "'")
  -- this could be deleted chars, or changed chars after an insert

  local patterns = utils.split_lines(deleted_chars)
  -- this seems to have no issues, while state.deleted just doesn't work right

  local deleted_entities = map.find_closest_to_player(patterns)
  if #deleted_chars > 0 and deleted_entities then
    -- message.notify("Deleted characters: '" .. deleted_chars .. "'")
    -- state.deleted just doesn't work
    -- local deleted_entities = state.deleted
    local present = map.present_in_buffer(deleted_entities)
    if present then
      -- message.notify("entities were not deleted '" .. deleted_chars .. "'")
      return
    end
    -- message.notify("entities were deleted '" .. deleted_chars .. "'")
    local deleted_e = ""
    for _, entity in ipairs(deleted_entities) do
      -- message.notify("Deleted entity: '" .. vim.inspect(entity) .. "'")
      deleted_e = deleted_e .. entity.movement.char
    end
    -- message.notify("Deleted entities: '" .. deleted_e .. "'")

    ---@type Entity[]
    local entities = {}
    local all_items = true
    for i = 1, #deleted_chars do
      local char = deleted_chars:sub(i, i)
      local found = false
      for e_i, entity in ipairs(deleted_entities) do
        if entity.movement.char == char then
          found = true
          if not state.player.inventory:can_pickup(entity) then
            all_items = false
          else
            table.insert(entities, entity)
            table.remove(deleted_entities, e_i)
          end
          break
        end
      end
      if not found and char ~= defs.floor then
        -- error("not found " .. char .. " " .. vim.inspect(deleted_entities))
        all_items = false
      end
    end
    if not all_items then
      vim.cmd("normal! u")
      -- message.notify("Can't pickup non items '" .. deleted_chars .. "'")
    else
      for _, entity in ipairs(entities) do
        state.player.inventory:pickup(entity)
        buffer.set_entity_at_cell(
          entity.movement.row,
          entity.movement.col,
          state.entity_generator.new_floor(entity.movement.row, entity.movement.col)
        )

        -- TODO: do this once for all entities
        -- in the real buffer too, otherwise it only updates on the next tick
        local line = vim.api.nvim_get_current_line()
        local new_line = line:sub(1, entity.movement.col)
          .. string.rep(defs.floor.char, #deleted_chars)
          .. line:sub(entity.movement.col or #line)
        vim.api.nvim_set_current_line(new_line)
      end
      -- -- deleted not always under cursor
      -- -- handles changes on one line
      -- -- TODO: handle changes on multiple lines
      -- local line = vim.api.nvim_get_current_line()
      -- local startCol, endCol = line:find(deleted_chars, 1, true)
      --
      -- local row = buffer.get_under_cursor()
      -- if startCol and endCol then
      --   for col = startCol, endCol do
      --     local entity = buffer.get_entity_at_pos(row, col)
      --     if entity then
      --       inventory.pickup(entity)
      --       -- fill in the deleted column in the next frame
      --       -- message.notify("replace pickup " .. i)
      --     end
      --     buffer.set_entity_at_cell(row, col, defs.new_floor(row, col))
      --   end
      -- end
      -- -- in the real buffer too, otherwise it only updates on the next tick
      -- local new_line = line:sub(1, startCol) .. string.rep(defs.floor.char, #deleted_chars) .. line:sub(endCol or #line)
      -- vim.api.nvim_set_current_line(new_line)
    end
  end
  vim.fn.setreg('"', "")
  state.deleted = {}
end

---comment
M.handle_yanked = function()
  local yanked_chars = vim.fn.getreg('"')
  -- message.notify("looking for '" .. yanked_chars .. "'")

  ---@type string[]
  local patterns = utils.split_lines(yanked_chars)
  local entities = map.find_closest_to_player(patterns)

  local names = {}
  if entities then
    for _, entity in ipairs(entities) do
      if entity.type ~= Def.DefType.floor then
        local search_success =
          chance.action_success(state.player.vision:search_skill(), 0.3, 0.1, state.player.vision.corpse_threshold)
        if entity.movement.visible or search_success then
          table.insert(names, entity.name)
        else
          table.insert(names, "unknown")
        end
      end
    end
  end

  local counts = utils.list_to_count_map(names)
  -- message.notify("found entities " .. vim.inspect(entities))
  local found = {}
  if entities then
    for name, count in pairs(counts) do
      table.insert(found, count .. " " .. name)
    end
    message.notify("Found " .. table.concat(found, ", "))
  else
    message.notify("Found nothing")
  end

  -- this blocks the change from seeing
  -- vim.fn.setreg('"', "")
end

return M
