--- map stuff
---

local M = {}

local defs = require("neohack.defs")
local buffer = require("neohack.buffer")

--- scan the buf, looking for points of interest
---@return Entity[] enemies
---@return table the first floor tile in top left
M.scan_buf = function()
  local first_floor = nil
  local enemies = {}
  local cells = buffer.cells
  for row_index, line in ipairs(cells) do
    for col_index, col in ipairs(line) do
      if col.char == defs.floor.char and not first_floor then
        first_floor = { row = row_index, col = col_index }
      end
      local enemy_def = defs.enemy_defs[col.char]
      if enemy_def then
        -- update enemy position
        col.row = row_index
        col.col = col_index
        table.insert(enemies, col)
      end
    end
  end

  -- message.notify("found enemies " .. vim.inspect(enemy_positions))
  return enemies, first_floor or { row = 1, col = 1 }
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
      -- TODO: add block_vision
      and cells[row][col].block_vision
      and cells[row][col].char ~= defs.floor.char
    then
      -- hidden
      return false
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

---comment
---@param view_distance integer
M.show_visible_line_of_sight = function(view_distance)
  local player_row, player_col = buffer.get_under_cursor()
  local cells = buffer.cells
  for row_index, line in ipairs(cells) do
    for col_index, char in ipairs(line) do
      if
        M.manhattan_distance(row_index, col_index, player_row, player_col) > view_distance
        or not M.is_visible_line_of_sight(player_row, player_col, row_index, col_index, cells)
      then
        char.visible = false
        -- setting highlights individually for non visible chars hurts performance a lot
        -- buffer.set_highlight(row_index, col_index, defs.hidden_highlight)
      else
        char.visible = true

        local enemy_def = defs.enemy_defs[char.char]
        local item_def = defs.item_defs[char.char]
        if item_def then
          buffer.set_highlight(row_index, col_index, defs.item_highlight)
        elseif enemy_def then
          buffer.set_highlight(row_index, col_index, defs.enemy_highlight)
        end
      end
    end
  end
end

---comment
M.all_visible = function()
  local cells = buffer.cells
  for _, line in ipairs(cells) do
    for _, char in ipairs(line) do
      char.visible = true
    end
  end
  buffer.write_buf()
end

---comment
---@return Entity
M.new_random_entity = function(row, col)
  local entity = defs.new_floor(row, col)
  if math.random() < 0.1 then
    entity = defs.new_random_of_type(M.terrain_defs, row, col)
  elseif math.random() < 0.03 then
    entity = defs.new_random_of_type(M.item_defs, row, col)
  elseif math.random() < 0.01 then
    entity = defs.new_random_of_type(M.enemy_defs, row, col)
  end
  return entity
end

-- Define constants for terrain types
local FLOOR = "floor"
local WALL = "wall"

--- Generate rooms and hallways using Drunkard's Walk algorithm
---@param map table
---@param start_row integer
---@param start_col integer
---@param walk_length integer
local function drunkards_walk(map, start_row, start_col, walk_length)
  local row, col = start_row, start_col
  local directions = {
    { 0, 1 }, -- right
    { 1, 0 }, -- down
    { 0, -1 }, -- left
    { -1, 0 }, -- up
  }

  for _ = 1, walk_length do
    -- Choose a random direction
    local dir = directions[math.random(#directions)]
    row = row + dir[1]
    col = col + dir[2]

    -- Ensure we're within map boundaries
    if row > 0 and row <= #map and col > 0 and col <= #map[row] then
      map[row][col] = FLOOR
    end
  end
end

---comment
---@param view_distance integer
---@return boolean
M.generate_new_map_sections = function(view_distance)
  local row, col = buffer.get_under_cursor()
  local new_section_generated = false

  -- Define the range within which to generate new map sections
  local range = view_distance

  local rowCount = #buffer.cells
  local rowOfPlayerColCount = #buffer.cells[row]

  if (row + range) > rowCount then
    -- message.notify("generating")
    local generateCount = (row + range) - rowCount
    for i = 1, generateCount do
      local newLine = {}
      for j = 1, rowOfPlayerColCount do
        table.insert(newLine, M.new_random_entity(i, j))
      end
      table.insert(buffer.cells, newLine)
    end
  end

  if (col + range) > rowOfPlayerColCount then
    new_section_generated = true
    local line_count = #buffer.cells
    for i = 1, line_count do
      local currentRowColCount = #buffer.cells[i]
      if (col + range) > currentRowColCount and math.abs(row - i) < range then
        local generateCount = (col + range) - currentRowColCount
        local newCells = {}
        for j = 1, generateCount do
          table.insert(newCells, defs.new_random_entity(i, j))
        end
        for _, newCel in ipairs(newCells) do
          table.insert(buffer.cells[i], newCel)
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

return M
