--- map stuff
---

local M = {}

local Def = require("neohack.def")
local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local view_buffer = require("neohack.vim.view_buffer")
local constant_defs = require("neohack.constant_defs")
local api = require("neohack.api")

--- scan the buf, looking for points of interest
---@param level integer
---@return Entity[] enemies
---@return Entity[] friends
---@return table the first floor tile in top left
M.scan_buf = function(level)
  local first_floor = nil
  local enemies = {}
  local friends = {}
  local cells = buffer.buffers[level].cells
  for row_index, line in ipairs(cells) do
    for col_index, col in ipairs(line) do
      if col.movement.char == defs.floor.char and not first_floor then
        first_floor = { row = row_index, col = col_index }
      end

      if col.type == Def.DefType.enemy and col.movement.char ~= constant_defs.enemy_corpse then
        table.insert(enemies, col)
      end

      if col.type == Def.DefType.friend and col.movement.char ~= constant_defs.enemy_corpse then
        table.insert(friends, col)
      end
    end
  end

  -- message.notify("found enemies " .. vim.inspect(enemy_positions))
  return enemies, friends, first_floor or { row = 1, col = 1 }
end

--- scan an area of the buf, looking for points of interest
---@param level integer
---@param row integer
---@param col integer
---@param range integer
---@return Entity[] enemies
---@return Entity[] items
M.scan_area = function(level, row, col, range)
  local enemies = {}
  local items = {}
  local cells = buffer.buffers[level].cells
  for row_index = row - range, row + range do
    for col_index = col - range, col + range do
      if cells[row_index] and cells[row_index][col_index] then
        local cell = cells[row_index][col_index]
        if cell.type == Def.DefType.enemy and cell.movement.char ~= constant_defs.enemy_corpse then
          table.insert(enemies, cell)
        elseif cell.type == Def.DefType.item then
          table.insert(items, cell)
        end
      end
    end
  end

  -- message.notify("found enemies " .. vim.inspect(enemy_positions))
  return enemies, items
end

--- Returns true if there is a line of sight between the player and the target
--- Using Bresenham's line algorithm
---@param row integer
---@param col integer
---@param target_row integer
---@param target_col integer
---@param cells Entity[][]
---@return boolean
M.is_visible_line_of_sight = function(row, col, target_row, target_col, cells)
  local start_row, start_col = row, col
  -- distance
  local dx = math.abs(target_col - col)
  local dy = math.abs(target_row - row)
  -- direction
  local sx = col < target_col and 1 or -1
  local sy = row < target_row and 1 or -1
  -- error term
  local err = dx - dy

  -- TODO: don't block if an item on the same as player
  while true do
    if row == target_row and col == target_col then
      -- direct line of sight visible
      return true
    elseif
      cells[row]
      and cells[row][col]
      and cells[row][col].attributes.block_vision
      and cells[row][col].movement.char ~= defs.floor.char
    then
      -- hidden
      -- cannot block yourself
      if row ~= start_row and col ~= start_col then
        return false
      end
    end
    -- keep looking
    local e2 = 2 * err
    if e2 > -dy then
      err = err - dy
      col = col + sx
    end
    if e2 < dx then
      err = err + dx
      row = row + sy
    end
  end
end

---comment
---@param r1 integer
---@param r2 integer
---@param c1 integer
---@param c2 integer
---@return integer distance
M.manhattan_distance = function(r1, c1, r2, c2)
  return math.abs(r1 - r2) + math.abs(c1 - c2)
end

---set the player's visible area
---@param view_distance integer
M.show_visible_line_of_sight = function(level, view_distance)
  local player_row, player_col = buffer.get_under_cursor()
  local cells = buffer.buffers[level].cells
  for row_index, line in ipairs(cells) do
    for col_index, entity in ipairs(line) do
      if
        not state.debug
        and (
          M.manhattan_distance(row_index, col_index, player_row, player_col) > view_distance
          or not M.is_visible_line_of_sight(player_row, player_col, row_index, col_index, cells)
        )
      then
        entity.movement.visible = false
        -- setting highlights individually for non visible chars hurts performance a lot
        -- view_buffer.set_highlight(row_index, col_index, constant_defs.hidden_highlight)
      else
        entity.movement.visible = true
        if entity.type == Def.DefType.terrain then
          entity.movement.seen = true
        end
        local hi = entity.highlight_group
        if hi then
          --TODO: highlights sometimes get cleared somehow
          api.render.set_highlight(row_index, col_index, hi)
        end
      end
    end
  end
end

--- find entities that are visible by an entity, doesn't apply sneak
---@param level integer
---@param viewer_entity Entity
---@param view_distance integer
---@return Entity[]
M.get_visible_entities = function(level, viewer_entity, view_distance)
  local found = {}
  local cells = buffer.buffers[level].cells
  -- limit to view_distance first, to limit nested loops
  -- for _, line in ipairs(cells) do
  for row_index = viewer_entity.movement.row - view_distance, viewer_entity.movement.row + view_distance do
    local line = cells[row_index]
    -- for _, entity in ipairs(line) do
    for col_index = viewer_entity.movement.col - view_distance, viewer_entity.movement.col + view_distance do
      if line then
        local entity = line[col_index]
        if entity then
          local result = M.is_entity_visible(cells, viewer_entity, entity, view_distance)
          if result then
            table.insert(found, result)
          end
        end
      end
    end
  end
  return found
end

---comment
---@param cells Entity[][]
---@param viewer_entity Entity
---@param entity Entity
---@param view_distance integer
---@return Entity?
M.is_entity_visible = function(cells, viewer_entity, entity, view_distance)
  local start_row, start_col = viewer_entity.movement.row, viewer_entity.movement.col
  local player_row, player_col = state.player.movement.row, state.player.movement.col
  local row_index, col_index = entity.movement.row, entity.movement.col
  if
    -- already limited to view_distance
    -- M.manhattan_distance(row_index, col_index, start_row, start_col) <= view_distance and
    M.is_visible_line_of_sight(start_row, start_col, row_index, col_index, cells)
    -- true
  then
    --visible
    local is_player = row_index == player_row and col_index == player_col
    local is_enemy = entity.type == Def.DefType.enemy
    local is_item = entity.type == Def.DefType.item
    local is_self = entity == viewer_entity
    if is_player then
      return state.player
    elseif not is_self and (is_enemy or is_item) then
      return entity
    end
  end
  return nil
end

---comment
M.all_visible = function(level)
  local cells = buffer.buffers[level].cells
  for _, line in ipairs(cells) do
    for _, cell in ipairs(line) do
      cell.movement.visible = true
    end
  end
end

---comment
---@param view_distance integer
---@return boolean
M.generate_new_map_sections = function(level, view_distance)
  local row, col = buffer.get_under_cursor()
  local new_section_generated = false

  -- Define the range within which to generate new map sections
  local range = view_distance

  local rowCount = #buffer.buffers[level].cells
  local rowOfPlayerColCount = #buffer.buffers[level].cells[row]

  if (row + range) > rowCount then
    -- message.notify("generating")
    local generateCount = (row + range) - rowCount
    for i = 1, generateCount do
      local newLine = {}
      for j = 1, rowOfPlayerColCount do
        table.insert(newLine, defs.new_random_entity(rowCount + i, j))
      end
      table.insert(buffer.buffers[level].cells, newLine)
    end
  end

  if (col + range) > rowOfPlayerColCount then
    new_section_generated = true
    local line_count = #buffer.buffers[level].cells
    for i = 1, line_count do
      local currentRowColCount = #buffer.buffers[level].cells[i]
      if (col + range) > currentRowColCount and math.abs(row - i) < range then
        local generateCount = (col + range) - currentRowColCount
        local newCells = {}
        for j = 1, generateCount do
          table.insert(newCells, defs.new_random_entity(i, currentRowColCount + j))
        end
        for _, newCel in ipairs(newCells) do
          table.insert(buffer.buffers[level].cells[i], newCel)
        end
      end
    end
  end

  -- add generated enemies to enemy list
  -- if new_section_generated then
  --   for _, value in ipairs(M.scan_and_get_enemies()) do
  --     table.insert(state.enemies, value)
  --   end
  -- end

  return new_section_generated
end

--TODO: deprecated
---comment
---@param level integer
---@return Entity[][]
-- M.find_deleted = function(level)
--   local new_buffer = view_buffer.read_a_buf(level)
--   local old_buffer = buffer.buffers[level].cells
--   -- TODO: this doesn't work properly on the last line
--   while #new_buffer < #old_buffer do
--     -- there are deleted lines
--     local cursor_row = vim.api.nvim_win_get_cursor(0)[1]
--     if cursor_row == #new_buffer then
--       cursor_row = cursor_row + 1
--     end
--     -- message.notify("inserted empty row at " .. cursor_row)
--     table.insert(new_buffer, cursor_row, {})
--   end
--   return M.find_deleted_positions(old_buffer, new_buffer)
-- end
-- -- Function to compare two states of the buffer and find deleted positions
-- ---comment
-- ---@param old_buffer Entity[][]
-- ---@param new_buffer Entity[][]
-- ---@return Entity[]
-- M.find_deleted_positions = function(old_buffer, new_buffer)
--   local deleted_positions = {}
--
--   for row = 1, #old_buffer do
--     for col = 1, #old_buffer[row] do
--       if old_buffer[row][col].movement.visible then
--         if not new_buffer[row] or not new_buffer[row][col] then
--           table.insert(deleted_positions, old_buffer[row][col])
--         elseif
--           new_buffer[row][col].movement.char ~= constant_defs.not_visible
--           and new_buffer[row][col].movement.char ~= old_buffer[row][col].movement.char
--         then
--           -- message.notify(old_buffer[row][col].movement.char .. " vs " .. new_buffer[row][col].movement.char)
--           table.insert(deleted_positions, old_buffer[row][col])
--         end
--       else
--         -- message.notify("not visible " .. vim.inspect(old_buffer[row][col]))
--       end
--     end
--   end
--
--   return deleted_positions
-- end

---comment
---@param grid Entity[][]
---@param row_start integer
---@param col_start integer
---@param pattern_lines string[]
---@return Entity[] | nil the cells if found nil if not found from the current starting pos
M.find_patterns = function(grid, row_start, col_start, pattern_lines)
  local matched_cells = {}
  for row_inner = 1, #pattern_lines do
    for col_inner = 1, #pattern_lines[row_inner] do
      local sub_pattern = pattern_lines[row_inner]:sub(col_inner, col_inner)
      local row = row_start + row_inner - 1
      local col = col_start + col_inner - 1
      local cell = grid[row][col]
      -- message.notify("looking at " .. cell.movement.char .. " " .. row .. " " .. col)
      -- not visible matches anything
      if cell.movement.char ~= sub_pattern and sub_pattern ~= constant_defs.not_visible then
        -- message.notify("no match " .. cell.movement.char .. " " .. sub_pattern)
        return nil
      end

      table.insert(matched_cells, cell)
    end
    -- after each row, start back at first col
    col_start = 1
  end
  return matched_cells
end

---comment
---@param grid Entity[][]
---@param pattern_lines string[]
---@return Entity[][]
M.find_all_matches = function(grid, pattern_lines)
  ---@type Entity[][]
  local matches = {}
  -- message.notify("looking for " .. vim.inspect(patterns))
  local pattern_width = #pattern_lines[1]
  for row_start = 1, #grid - #pattern_lines + 1 do
    for col_start = 1, #grid[row_start] - pattern_width + 1 do
      local matched_cells = M.find_patterns(grid, row_start, col_start, pattern_lines)
      if matched_cells then
        -- message.notify("got match " .. row_start .. " " .. col_start)
        table.insert(matches, matched_cells)
      end
    end
  end

  return matches
end

---comment
---@param level integer
---@param pattern_lines string[] a multiline pattern to match
---@param player_row integer
---@param player_col integer
---@return Entity[] | nil
M.find_closest_match = function(level, pattern_lines, player_row, player_col)
  if #pattern_lines == 0 then
    return nil
  end
  local cells = buffer.buffers[level].cells
  local matches = M.find_all_matches(cells, pattern_lines)
  if #matches == 0 then
    return nil
  end

  local closest_match = nil
  local min_distance = math.huge

  for _, match in ipairs(matches) do
    local first_cell = match[1]
    local distance = math.abs(player_row - first_cell.movement.row) + math.abs(player_col - first_cell.movement.col)
    if distance < min_distance then
      closest_match = match
      min_distance = distance
    end
  end

  return closest_match
end

---comment
---@param patterns string[]
---@return Entity[]|nil
M.find_closest_to_player = function(patterns)
  local player_row, player_col = buffer.get_under_cursor()
  return M.find_closest_match(state.current_level, patterns, player_row, player_col)
end

---comment
---@param entities Entity[]
---@return boolean if entities are all the same in the real view buffer
M.present_in_buffer = function(entities)
  local cells = view_buffer.read_buf_chars()
  for _, entity in ipairs(entities) do
    local char = cells[entity.movement.row][entity.movement.col]
    if char ~= entity.movement.char then
      -- message.notify("difference '" .. entity.movement.char .. "'!='" .. char .. "' at " .. entity.movement.row .. " " .. entity.movement.col)
      return false
    else
      -- message.notify("no difference '" .. entity.movement.char .. "'=='" .. char .. "' at " .. entity.movement.row .. " " .. entity.movement.col)
    end
  end
  return true
end

--- Initialize a solid map of walls
---@param rows integer height
---@param cols integer width
---@return Entity[][]
local function initialize_map(rows, cols)
  local map = {}
  for i = 1, rows do
    map[i] = {}
    for j = 1, cols do
      map[i][j] = defs.new_entity_from_char("#", i, j)
    end
  end
  return map
end

--- Function to perform the drunkard's walk algorithm
---@param map Entity[][] The map to modify
---@param start_row integer Starting row for the walk
---@param start_col integer Starting column for the walk
---@param steps integer The number of steps to perform
---@return integer, integer The ending row and column
local function drunkards_walk(map, start_row, start_col, steps)
  local rows = #map
  local cols = #map[1]
  local row, col = start_row, start_col
  local max_dist = 0
  local end_row = row
  local end_col = col

  for _ = 1, steps do
    local new = defs.new_random_entity(row, col)
    map[row][col] = new
    local direction = math.random()
    if direction < 0.20 and row > 1 then
      row = row - 1 -- Move up
    elseif direction < 0.40 and row < rows then
      row = row + 1 -- Move down
    elseif direction < 0.70 and col > 1 then
      col = col - 1 -- Move left
    elseif direction < 1.0 and col < cols then
      col = col + 1 -- Move right
    end

    local dist = math.abs(row - start_row) + math.abs(col - start_col)
    if dist > max_dist then
      max_dist = dist
      end_row = row
      end_col = col
    end
  end
  return end_row, end_col
end

--- Function to generate a new map using drunkard's walk
---@param rows integer total height
---@param cols integer total width
---@param steps integer Number of steps for the drunkard's walk
M.generate_new_map = function(rows, cols, steps)
  local map = initialize_map(rows, cols)

  local start_row = math.random(1, rows)
  local start_col = math.random(1, cols)
  -- local start_row = 1
  -- local start_col = 1

  local end_row, end_col = drunkards_walk(map, start_row, start_col, steps)

  -- start of the walk
  map[start_row][start_col] = defs.new_up(start_row, start_col)

  -- furthest from start
  map[end_row][end_col] = defs.new_down(end_row, end_col)
  return map
end

return M
