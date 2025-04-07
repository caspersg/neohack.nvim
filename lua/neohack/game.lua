local tick_timer = require("neohack.tick_timer")
local view_buffer = require("neohack.view_buffer")
local defs = require("neohack.defs")
--- the overall game
---

local M = {
  game_levels = {},
  open_ui = nil,
}

local message = require("neohack.message")
local edits = require("neohack.edits")
local Player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local actions = require("neohack.actions")
local event = require("neohack.event")
local generated_defs = require("neohack.generated_defs")
local utils = require("neohack.utils")
local api = require("neohack.api")

---comment
M.start_game = function()
  state.init_state(Player.new())
  generated_defs.init()

  M.open_ui()

  if #utils.keys(buffer.buffers) == 0 then
    M.create_new_buffer(nil)
  else
    local bufnr = buffer.levels[1]
    M.setup_buffer(buffer.buffers[bufnr].bufnr, 1)
  end

  state.entity_generator.new_floor = defs.new_floor
  state.entity_generator.new_entity_from_char = defs.new_entity_from_char
  state.scan_area = map.scan_area
  state.get_visible_entities = map.get_visible_entities

  state.player.handle_down = M.handle_down
  state.player.handle_up = M.handle_up
  message.notify("New game started.")
  actions.actions.help()
end

M.create_new_buffer = function(lines)
  local bufnr, level = buffer.create_new_buffer(lines)

  -- small map
  -- buffer.buffers[bufnr].cells = map.generate_new_map(20, 20, 1000)
  -- large map
  buffer.buffers[bufnr].cells = map.generate_new_map(30, 160, 10000)

  buffer.write_buf(bufnr)
  M.setup_buffer(bufnr, level)
end

M.setup_buffer = function(bufnr, level)
  state.current_bufnr = bufnr
  state.current_floor = level
  local _, _, first_floor = map.scan_buf(bufnr)
  view_buffer.setup_buffer(bufnr, buffer.buffers[bufnr], first_floor, {
    handle_moved = M.handle_moved,
    handle_insert = M.handle_insert,
    handle_insert_enter = M.handle_insert_enter,
    handle_changed = M.handle_changed,
    handle_yanked = M.handle_yanked,
  })
  actions.setup(bufnr, M.tick)
  -- write to hide full map
  buffer.write_buf(bufnr)
end

M.handle_down = function()
  local new_level = state.current_floor + 1
  local bufnr = buffer.levels[new_level]
  if not bufnr then
    M.create_new_buffer({ " " })
  else
    state.current_floor = new_level
    state.current_bufnr = bufnr
    view_buffer.setup_buffer(bufnr, buffer.buffers[bufnr], nil, {
      handle_moved = M.handle_moved,
      handle_insert = M.handle_insert,
      handle_insert_enter = M.handle_insert_enter,
      handle_changed = M.handle_changed,
      handle_yanked = M.handle_yanked,
    })
  end
  return state.current_floor
end

M.handle_up = function()
  local new_level = state.current_floor - 1
  local bufnr = buffer.levels[new_level]
  if not bufnr then
    return nil
  else
    state.current_floor = new_level
    state.current_bufnr = bufnr
    vim.api.nvim_set_current_buf(bufnr)
    return state.current_floor
  end
end

---comment
M.handle_moved = function()
  message.debug("handle_moved")
  if state.player.health:is_dead() then
    M.end_game()
  end
  M.tick()
end

---comment
M.handle_insert = function()
  message.debug("handle_insert")
  if state.player.health:is_dead() then
    M.end_game()
  end
  edits.handle_insert()
end

---comment
M.handle_insert_enter = function()
  edits.handle_insert_enter()
end

---TODO: deprecated cursor moved also handles changed
---comment
M.handle_changed = function()
  message.debug("handle_changed")
  -- if state.player.health:is_dead() then
  --   M.end_game()
  -- end
  -- message.notify("changed")
  -- if not event.in_sneak_move() then
  --   edits.handle_changed()
  -- end
end

---comment
M.handle_yanked = function()
  message.debug("handle_yanked")
  edits.handle_yanked()
end

---comment
M.end_game = function()
  vim.schedule(function()
    for bufnr, _ in pairs(buffer.buffers) do
      local _, _, first_floor = map.scan_buf(bufnr)
      view_buffer.setup_buffer(bufnr, buffer.buffers[bufnr], first_floor, nil)
      map.all_visible(bufnr)
    end
    buffer.end_game()
  end)
end

---comment
M.tick = function()
  -- vim.api.nvim_buf_add_highlight(M.bufnr, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  buffer.tick(function()
    --TODO: nvim crashes on long waits or after too many turns
    state.turn_counter = state.turn_counter + 1
    message.notify("turn", state.turn_counter)

    edits.handle_insert_exit() -- do this before setting player pos
    state.player:set_position_from_cursor()

    -- map.generate_new_map_sections(state.current_bufnr, state.player.attributes.view_distance)
    map.show_visible_line_of_sight(state.current_bufnr, state.player.vision:view_distance())

    -- detect deleted on every turn
    -- state.deleted = map.find_deleted(state.current_bufnr)

    -- cursor moved also triggered on change
    if not event.in_sneak_move() then
      edits.handle_changed()
    end

    tick_timer.on_tick()

    event.player_move()

    event.move_entities()

    state.player:set_cursor_from_position()

    if state.player.health:is_dead() then
      M.end_game()
    end

    actions.dynamic_keymaps(state.current_bufnr)
  end)
end

M.status_line = function()
  local line, col = api.cursor.get()
  col = col + 1

  local mode = vim.fn.mode()
  local game_mode = {
    n = "walking",
    i = "action",
    v = "sneaking",
    V = "sneaking",
    ["\22"] = "sneaking", -- CTRL-V
  }
  return string.format(
    " %s | floor %s | turn %s | health %s | position %d,%d ",
    game_mode[mode] or mode,
    state.current_floor,
    state.turn_counter,
    state.player.attributes.health,
    line,
    col
  )
end

return M
