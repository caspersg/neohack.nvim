local buffer = require("neohack.buffer")
local state = require("neohack.state")
local love_cursor = require("neohack.love2d.cursor")
local message = require("neohack.message")
local api = require("neohack.api")
local Def = require("neohack.def")
local chance = require("neohack.chance")

local M = {

  ---@type string
  mode = "walking",
}

local function get_lines()
  return buffer.cells_to_render(buffer.buffers[state.current_level].cells)
end

---@return string
M.get_mode = function()
  return M.mode
end

M.h = function()
  love_cursor.move(0, -1)
  return true
end
M.j = function()
  love_cursor.move(1, 0)
  return true
end
M.k = function()
  love_cursor.move(-1, 0)
  return true
end
M.l = function()
  love_cursor.move(0, 1)
  return true
end

M.x = function()
  local row, col = love_cursor.get()
  local entity = buffer.get_entity_at_pos(row, col, true)
  message.debug("try pickup", entity.name)
  if state.player.inventory:can_pickup(entity) then
    state.player.inventory:pickup_off_floor(entity)
  end
  return true
end

M.w = function()
  local row, col = api.cursor.get()
  local new_row, new_col = M.word(row, col)
  if new_row and new_col then
    api.cursor.set(new_row, new_col)
  end
  return true
end
M.b = function()
  local row, col = api.cursor.get()
  local new_row, new_col = M.back_word(row, col)
  if new_row and new_col then
    api.cursor.set(new_row, new_col)
  end
  return true
end

M.f = function(char)
  local cursor_row, cursor_col = api.cursor.get()
  local lines = get_lines()
  local line = lines[cursor_row]
  for col_index = cursor_col + 1, #line do
    local c = string.sub(line, col_index, col_index)
    if c == char then
      love_cursor.set(cursor_row, col_index)
    end
  end
  return true
end
M.F = function(char)
  local cursor_row, cursor_col = api.cursor.get()
  local lines = get_lines()
  local line = lines[cursor_row]
  for col_index = cursor_col - 1, 1, -1 do
    local c = string.sub(line, col_index, col_index)
    if c == char then
      love_cursor.set(cursor_row, col_index)
    end
  end
  return true
end

M.t = function(char)
  local cursor_row, cursor_col = api.cursor.get()
  local lines = get_lines()
  local line = lines[cursor_row]
  for col_index = cursor_col, #line do
    local c = string.sub(line, col_index + 1, col_index + 1)
    if c == char then
      love_cursor.set(cursor_row, col_index)
    end
  end
  return true
end
M.T = function(char)
  local cursor_row, cursor_col = api.cursor.get()
  local lines = get_lines()
  local line = lines[cursor_row]
  for col_index = cursor_col, 1, -1 do
    local c = string.sub(line, col_index - 1, col_index - 1)
    if c == char then
      love_cursor.set(cursor_row, col_index)
    end
  end
  return true
end

M.y = function()
  if M.mode ~= "sneaking" then
    message.notify("You can only search while sneaking")
    return
  end
  local cursor_row, cursor_col = api.cursor.get()
  local entity = buffer.get_entity_at_pos(cursor_row, cursor_col, true)

  if entity ~= nil and entity.type ~= Def.DefType.floor then
    local search_success =
      chance.action_success(state.player.vision:search_skill(), 0.3, 0.1, state.player.vision.corpse_threshold)
    if entity.movement.visible or search_success then
      local entry = entity.name
      if #entity.inventory:get_wearing() > 0 then
        entry = entry .. " (" .. entity.inventory:get_wearing() .. ")"
      end
      message.notify("Found " .. entry)
    else
      message.notify("Found unkown")
    end
  else
    message.notify("Found nothing")
  end
end

M.search = function(pattern)
  message.debug("searching for '" .. pattern .. "'")
  local cursor_row, cursor_col = api.cursor.get()
  local new_row, new_col = M.find_pattern(cursor_row, cursor_col, pattern)
  if new_row and new_col then
    api.cursor.set(new_row, new_col)
  end
  return true
end

M.back_search = function(pattern)
  message.debug("searching for '" .. pattern .. "'")
  local cursor_row, cursor_col = api.cursor.get()
  local new_row, new_col = M.back_find_pattern(cursor_row, cursor_col, pattern)
  if new_row and new_col then
    api.cursor.set(new_row, new_col)
  end
  return true
end

M.gg = function()
  local _, cursor_col = api.cursor.get()
  local lines = get_lines()
  love_cursor.set(1, math.min(cursor_col, #lines[1]))
  return true
end
M.G = function()
  local _, cursor_col = api.cursor.get()
  local lines = get_lines()
  love_cursor.set(#lines, math.min(cursor_col, #lines[#lines]))
  return true
end

M.v = function()
  M.mode = "sneaking"
  love_cursor.set_mode(M.mode)
end

M.V = function()
  M.mode = "aiming"
  love_cursor.set_mode(M.mode)
end

M.C_v = function()
  M.mode = "other"
  love_cursor.set_mode(M.mode)
end

M.set_walking = function()
  M.mode = "walking"
  love_cursor.set_mode(M.mode)
end

M.find_pattern = function(cursor_row, cursor_col, pattern)
  local lines = get_lines()
  for row_index = cursor_row, #lines do
    local line = lines[row_index]
    local col_index = 1
    if row_index == cursor_row then
      col_index = cursor_col + 1
    end
    local sub_line = string.sub(line, col_index, #line)
    local relative_col = string.find(sub_line, pattern)
    if relative_col then
      local col = col_index + relative_col - 1
      message.debug("pattern found at " .. row_index .. " " .. col)
      return row_index, col
    end
  end
  message.debug("pattern not found " .. pattern)
end

M.back_find_pattern = function(cursor_row, cursor_col, pattern)
  local lines = get_lines()
  for row_index = cursor_row, 1, -1 do
    local line = lines[row_index]
    local col_index = #line
    if row_index == cursor_row then
      col_index = cursor_col - 1
    end
    for offset = col_index, 1, -1 do
      local sub_line = string.sub(line, offset, col_index)
      local relative_col = string.find(sub_line, pattern)
      if relative_col then
        local col = offset + relative_col - 1
        message.debug("pattern found at " .. row_index .. " " .. col)
        return row_index, col
      end
    end
  end
  message.debug("pattern not found " .. pattern)
end

--- find start of next word
---@param cursor_row any
---@param cursor_col any
---@return integer|nil
---@return integer|nil
M.word = function(cursor_row, cursor_col)
  local lines = get_lines()
  local found_space = false
  for row_index = cursor_row, #lines do
    local line = lines[row_index]
    local col_start = 1
    if row_index == cursor_row then
      col_start = cursor_col
    end
    for col_index = col_start, #line do
      local char = string.sub(line, col_index, col_index)
      if found_space and char ~= " " then
        return row_index, col_index
      elseif char == " " then
        found_space = true
      end
    end
    found_space = true -- newline counts as space
    cursor_col = 1
  end
  return nil, nil
end

--- find start of next word
---@param cursor_row any
---@param cursor_col any
---@return integer|nil
---@return integer|nil
M.back_word = function(cursor_row, cursor_col)
  local lines = get_lines()
  local found_space = false
  for row_index = cursor_row, 1, -1 do
    local line = lines[row_index]
    local col_start = #line
    if row_index == cursor_row then
      col_start = cursor_col
    end
    for col_index = col_start, 1, -1 do
      local char = string.sub(line, col_index, col_index)
      if found_space and char ~= " " then
        return row_index, col_index
      elseif char == " " then
        found_space = true
      end
    end
    found_space = true -- newline counts as space
    cursor_col = #line
  end
  return nil, nil
end

return M
