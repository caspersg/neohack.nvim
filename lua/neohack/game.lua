--- the overall game
---

local M = {
  game_levels = {},
}

local message = require("neohack.message")
local edits = require("neohack.edits")
local player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local actions = require("neohack.actions")
local event = require("neohack.event")
local utils = require("neohack.utils")

---comment
M.start_game = function()
  message.open()
  state.init_state()
  state.player.alive = true
  vim.fn.setreg('"', "")

  if #utils.keys(buffer.buffers) == 0 then
    -- TODO: start from existing buffer
    message.notify(
      "no buffers current level "
        .. state.current_level
        .. " "
        .. vim.inspect(buffer.levels)
        .. " "
        .. vim.inspect(utils.keys(buffer.buffers))
    )
    M.create_new_buffer(nil)
  else
    message.notify(
      "before setup current level "
        .. state.current_level
        .. " "
        .. vim.inspect(buffer.levels)
        .. " "
        .. vim.inspect(utils.keys(buffer.buffers))
    )
    local bufnr = buffer.levels[1]
    M.setup_buffer(buffer.buffers[bufnr].bufnr, 1)
  end

  player.handle_down = M.handle_down
  player.handle_up = M.handle_up
  message.notify("Start game")
  actions.help()
end

M.create_new_buffer = function(lines)
  local bufnr, level = buffer.create_new_buffer(lines, {
    handle_moved = M.handle_moved,
    handle_insert = M.handle_insert,
    handle_changed = M.handle_changed,
    handle_yanked = M.handle_yanked,
  })
  M.setup_buffer(bufnr, level)
end

M.setup_buffer = function(bufnr, level)
  state.current_bufnr = bufnr
  state.current_level = level
  local _, first_floor = map.scan_buf(bufnr)
  buffer.setup_buffer(bufnr, first_floor)
  actions.setup(bufnr)

  message.notify("after setup current level " .. state.current_level .. " " .. vim.inspect(buffer.levels))
end

M.handle_down = function()
  message.notify("before current level " .. state.current_level .. " " .. vim.inspect(buffer.levels))
  local new_level = state.current_level + 1
  local bufnr = buffer.levels[new_level]
  if not bufnr then
    M.create_new_buffer({ " " })
  else
    state.current_level = new_level
    state.current_bufnr = bufnr
    buffer.setup_buffer(bufnr, nil)
  end
  message.notify("after current level " .. state.current_level .. " " .. vim.inspect(buffer.levels))
  return state.current_level
end

M.handle_up = function()
  local new_level = state.current_level - 1
  local bufnr = buffer.levels[new_level]
  if not bufnr then
    return nil
  else
    state.current_level = new_level
    state.current_bufnr = bufnr
    vim.api.nvim_set_current_buf(bufnr)
    return state.current_level
  end
end

---comment
M.handle_moved = function()
  -- message.notify("tick")
  if player.is_dead() then
    M.end_game()
  end
  state.move_counter = state.move_counter + 1
  M.tick()
end

---comment
M.handle_insert = function()
  if player.is_dead() then
    M.end_game()
  end
  local char = vim.api.nvim_get_vvar("char")
  edits.handle_insert(char)
end

---comment
M.handle_changed = function()
  if player.is_dead() then
    M.end_game()
  end
  -- message.notify("changed")
  if not event.in_sneak_move() then
    edits.handle_changed()
  end
end

---comment
M.handle_yanked = function()
  -- message.notify("yanked")
  edits.handle_yanked()
end

---comment
M.end_game = function()
  vim.schedule(function()
    for bufnr, _ in pairs(buffer.buffers) do
      local _, first_floor = map.scan_buf(bufnr)
      vim.api.nvim_set_current_buf(bufnr)
      buffer.set_cursor(first_floor.row, first_floor.col)
      map.all_visible(bufnr)
    end
    buffer.end_game()
  end)
end

---comment
M.tick = function()
  -- vim.api.nvim_buf_add_highlight(M.bufnr, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  buffer.tick(function()
    event.player_move()

    event.move_enemies()

    if player.is_dead() then
      M.end_game()
    end

    map.generate_new_map_sections(state.current_bufnr, state.player.attributes.view_distance)
    map.show_visible_line_of_sight(state.current_bufnr, state.player.attributes.view_distance)
  end)
end

return M
