--- map stuff
---

local M = {}

local defs = require("neohack.defs")
local message = require("neohack.message")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local player = require("neohack.player")

M.manhattan_distance = function(r1, c1, r2, c2)
  return math.abs(r1 - r2) + math.abs(c1 - c2)
end

---comment
---@param mover any 1 indexed
---@param target any 1 indexed
---@return table sorted moves sorted by closest
M.moves_by_distance = function(mover, target)
  local moves_with_distances = {}
  for index, move in pairs(mover.moves(mover)) do
    local distance = M.manhattan_distance(move.row, move.col, target.row, target.col)
    table.insert(moves_with_distances, { dir = move.dir, row = move.row, col = move.col, dist = distance })
  end
  table.sort(moves_with_distances, function(a, b)
    return a.dist < b.dist
  end)
  return moves_with_distances
end

M.update = function()
  -- add new enemies to enemy list
  for _, value in ipairs(M.scan_and_get_enemies()) do
    table.insert(state.enemies, value)
  end

  -- TODO: do we need to mark the player?
  -- remove extra @s
  -- local cRow, cCol = buffer.get_under_cursor()
  -- local lines = buffer.lines
  -- for row, line in ipairs(lines) do
  --   for col = 1, #line do
  --     local char = line:sub(col, col)
  --     if char == defs.player and (cRow ~= row or cCol ~= col) then
  --       buffer.replace_char_at(row, col, defs.floor)
  --     end
  --   end
  -- end
end

M.scan_and_get_enemies = function()
  local first_floor = nil
  local enemy_positions = {}
  local lines = buffer.lines
  for row_index, line in ipairs(lines) do
    for col_index, col in ipairs(line) do
      if col.char == defs.floor and not first_floor then
        first_floor = { row = row_index, col = col_index }
      end
      local enemy_def = defs.enemy_defs[col.char]
      if enemy_def then
        local foundRow = state.get_enemy(row_index, col_index)
        if not foundRow then
          -- keep existing enemy record
          table.insert(enemy_positions, M.new_enemy(enemy_def, row_index, col_index))
        end
      end
    end
  end

  -- message.notify("found enemies " .. vim.inspect(enemy_positions))
  return enemy_positions, first_floor or { row = 1, col = 1 }
end

--- Returns true if there is a line of sight between the player and the target
--- Using Bresenham's line algorithm
---@param row any
---@param col any
---@param target_row any
---@param target_col any
---@param lines any
---@return boolean
M.is_visible_line_of_sight = function(row, col, target_row, target_col, lines)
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
      lines[row]
      and lines[row][col]
      -- TODO: add block_vision
      -- and lines[player_row][player_col].block_vision
      and lines[row][col].char ~= defs.floor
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

M.show_visible_line_of_sight = function()
  local player_row, player_col = buffer.get_under_cursor()
  local lines = buffer.lines
  for row_index, line in ipairs(lines) do
    for col_index, char in ipairs(line) do
      if
        not M.is_visible_line_of_sight(player_row, player_col, row_index, col_index, lines)
        or M.manhattan_distance(row_index, col_index, player_row, player_col) > player.view_distance
      then
        char.visible = false
        buffer.set_highlight(row_index, col_index, defs.hidden_highlight)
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

M.all_visible = function()
  local lines = buffer.lines
  for _, line in ipairs(lines) do
    for _, char in ipairs(line) do
      char.visible = true
    end
  end
  buffer.write_buf()
end

M.generate_new_map_sections = function()
  local row, col, curr = buffer.get_under_cursor()
  local new_section_generated = false

  -- Define the range within which to generate new map sections
  local range = 2
  local generateCount = 1

  local currentRows = #buffer.lines
  local currentCols = #buffer.lines[row]

  if (row + range) > currentRows then
    message.notify("generating")
    new_section_generated = true

    for i = 1, generateCount do
      local newLine = {}
      for j = 1, currentCols do
        table.insert(newLine, { char = defs.pick_random_char(), visible = true })
      end
      table.insert(buffer.lines, newLine)
    end
  end

  if (col + range) > currentCols then
    new_section_generated = true
    local line_count = #buffer.lines
    for i = 1, line_count do
      local newCols = {}
      for j = 1, generateCount do
        table.insert(newCols, defs.pick_random_char())
      end
      for index, newCol in ipairs(newCols) do
        table.insert(buffer.lines[i], { char = newCol, visible = true })
      end
    end
  end

  -- add generated enemies to enemy list
  if new_section_generated then
    for _, value in ipairs(M.scan_and_get_enemies()) do
      table.insert(state.enemies, value)
    end
  end

  return new_section_generated
end

M.new_enemy = function(enemy_def, row, col)
  local enemy = {}
  for k, v in pairs(enemy_def) do
    enemy[k] = v
  end
  enemy.row = row
  enemy.col = col
  enemy.hit_highlight = nil
  return enemy
end

return M
