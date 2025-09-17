local tick_timer = require("neohack.tick_timer")
local defs = require("neohack.defs")

--- the overall game
---

local M = {
  game_levels = {},
  open_ui = nil,
  generations = 0,
}

local message = require("neohack.message")
local Player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local actions = require("neohack.actions")
local event = require("neohack.event")
local generated_defs = require("neohack.generated_defs")
local api = require("neohack.api")

---comment
M.start_game = function()
  state.init_state(Player.new())
  generated_defs.init()

  M.open_ui()

  local level = 1
  local buff = buffer.buffers[level]
  if buff == nil then
    M.create_new_buffer(level)
  else
    M.setup_buffer(level)
  end

  state.entity_generator.new_floor = defs.new_floor
  state.entity_generator.new_entity_from_char = defs.new_entity_from_char
  state.scan_area = map.scan_area
  state.get_visible_entities = map.get_visible_entities

  state.player.handle_down = M.handle_down
  state.player.handle_up = M.handle_up
  message.notify("Welcome to NeoHack!")
  message.notify("You are the cursor, explore the dungeon and see how deep it is.")
  actions.actions.help()
  state.running = true
end

---
---@param level integer
M.create_new_buffer = function(level)
  api.render.new_view(level)
  buffer.setup_new_buffer(level)

  -- small map
  -- buffer.buffers[bufnr].cells = map.generate_new_map(20, 20, 1000)
  -- large map
  buffer.buffers[level].cells = map.generate_new_map(state.rows, state.cols, M.generations)

  M.setup_buffer(level)
end

M.setup_buffer = function(level)
  state.current_level = level
  M.setup_view_buffer()
  local _, _, first_floor = map.scan_buf(level)
  if first_floor then
    api.cursor.set(first_floor.row, first_floor.col)
  end
  actions.setup(M.tick)
end

M.setup_view_buffer = function()
  buffer.write_buf()
  api.render.setup_view({
    handle_moved = M.handle_moved,
    handle_insert = M.handle_insert,
    handle_insert_enter = M.handle_insert_enter,
    handle_changed = M.handle_changed,
    handle_yanked = M.handle_yanked,
  })
end

M.handle_down = function()
  local new_level = state.current_level + 1
  local buff = buffer.buffers[new_level]
  if not buff then
    M.create_new_buffer(new_level)
    -- TODO:Not finding blank space for some reason
  else
    state.current_level = new_level

    M.setup_view_buffer()
  end
  return state.current_level
end

M.handle_up = function()
  local new_level = state.current_level - 1
  local buff = buffer.buffers[new_level]
  if not buff then
    return nil
  else
    state.current_level = new_level
    M.setup_view_buffer()
    return state.current_level
  end
end

---comment
M.handle_moved = function()
  message.debug("handle_moved")
  M.tick()
end

---comment
M.handle_insert = function()
  message.debug("handle_insert")
  if state.player.health:is_dead() then
    M.end_game()
  end
  api.edits.handle_insert()
end

---comment
M.handle_insert_enter = function()
  api.edits.handle_insert_enter()
end

---TODO: deprecated cursor moved also handles changed
---comment
M.handle_changed = function()
  message.debug("handle_changed")
  -- if state.player.health:is_dead() then
  --   M.end_game()
  -- end
  -- message.notify("changed")
  -- if not api.keymaps.in_sneak_mode() then
  --   api.edits.handle_changed()
  -- end
end

---comment
M.handle_yanked = function()
  message.debug("handle_yanked")
  api.edits.handle_yanked()
end

---comment
M.end_game = function()
  -- TODO: is this schedule needed?
  -- api.async.later(function()
  for level, _ in pairs(buffer.buffers) do
    map.all_visible(level)
    -- TODO: do we need to write to the other buffers?
    -- buffer.write_buf()
    api.render.unsetup_view()
  end
  -- just write the current buffer
  buffer.write_buf()
  -- end)
  state.running = false
end

--- game tick
M.tick = function()
  if state.animating then
    message.debug("animating so skip tick")
    return
  end
  M.turn_logic()
  buffer.write_buf()
  buffer.animations()
end

---@param game_time_ms number game timer in ms
---@return boolean if any updates were made
M.realtime_tick = function(game_time_ms)
  return event.move_entities(game_time_ms)
end

M.turn_logic = function()
  --TODO: nvim crashes on long waits or after too many turns
  state.turn_counter = state.turn_counter + 1
  message.debug("turn", state.turn_counter)

  if state.player.health:is_dead() then
    M.end_game()
  end

  api.edits.handle_insert_exit() -- do this before setting player pos
  state.player:set_position_from_cursor()

  map.show_visible_line_of_sight(state.current_level, state.player.vision:view_distance())

  -- detect deleted on every turn
  -- state.deleted = map.find_deleted()

  -- cursor moved also triggered on change
  if not api.keymaps.in_sneak_mode() then
    api.edits.handle_changed()
  end

  tick_timer.on_tick()

  event.player_move()

  if not state.realtime then
    M.realtime_tick(api.async.get_time())
  end

  state.player:set_cursor_from_position()

  if state.player.health:is_dead() then
    M.end_game()
  end

  state.player:handle_bounce()

  api.keymaps.dynamic_keymaps()
end

M.status_line = function()
  local line, col = api.cursor.get()

  local mode = api.keymaps.get_mode()
  return string.format(
    " %s | floor %s | turn %s | health %s | position %d,%d ",
    mode,
    state.current_level,
    state.turn_counter,
    state.player.attributes.health,
    line,
    col
  )
end

return M
