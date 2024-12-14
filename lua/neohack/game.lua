--- the overall game
---

local M = {
  game_bufnr = nil,
}

local defs = require("neohack.defs")
local message = require("neohack.message")
local edits = require("neohack.edits")
local player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local actions = require("neohack.actions")

---comment
M.start_game = function()
  buffer.handle_moved = M.handle_moved
  buffer.handle_insert = M.handle_insert
  buffer.handle_changed = M.handle_changed
  buffer.handle_yanked = M.handle_yanked
  M.game_bufnr = buffer.copy_buffer()
  message.open()
  state.init_state()

  buffer.read_buf()
  local _, first_floor = map.scan_buf()
  buffer.set_cursor(first_floor.row, first_floor.col)
  player.alive = true
  vim.fn.setreg('"', "")

  buffer.add_handlers()

  local bufnr = buffer.setup_game_buffer()
  actions.setup(bufnr)
  message.notify("Start game " .. player.show_inventory())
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
  edits.handle_changed()
end

---comment
M.handle_yanked = function()
  -- message.notify("yanked")
  edits.handle_yanked()
end

---comment
M.end_game = function()
  vim.schedule(function()
    map.all_visible()
    buffer.remove_handlers()
    buffer.handle_moved = nil
    buffer.handle_insert = nil
    buffer.handle_changed = nil
    buffer.handle_yanked = nil
    buffer.restore_original_settings()
  end)
end

---comment
M.tick = function()
  -- vim.api.nvim_buf_add_highlight(M.bufnr, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  buffer.tick(function()
    player.player_move()

    M.enemy_move()
    if player.is_dead() then
      M.end_game()
    end

    map.generate_new_map_sections(player.view_distance)
    map.show_visible_line_of_sight(player.view_distance)
  end)
end

---comment
---@param mover Entity
---@param move Move
local function make_move(mover, move)
  local char = buffer.get_char_at(move.row, move.col)
  if char == defs.floor.char and move.row > 0 and move.col > 0 then
    -- message.notify("making move " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    buffer.set_entity_at_cell(mover.row, mover.col, defs.new_floor(mover.row, mover.col))
    buffer.set_highlight(mover.row, mover.col, nil)

    buffer.set_entity_at_cell(move.row, move.col, mover)
    -- TODO: without this it leaves a hit to the enemy location
    if mover.visible then
      buffer.set_highlight(move.row, move.col, defs.enemy_highlight)
    end
  else
    -- message.notify("can't move to " .. vim.inspect(mover) .. " " .. vim.inspect(move))
  end
end

---comment
---@param mover Entity
---@param row integer
---@param col integer
M.move_closer_to = function(mover, row, col)
  local moves = mover:moves_by_distance(row, col)
  -- message.notify("moves " .. vim.inspect(moves))
  if math.random() < mover.randomness then
    -- randomly do a random move
    -- message.notify("random move")
    make_move(mover, moves[math.random(#moves)])
  else
    for _, move in ipairs(moves) do
      local char = buffer.get_char_at(move.row, move.col)
      if char then
        -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
        -- invincible for a couple of moves
        if char == defs.player then
          if state.move_counter < 2 then
            player.dodge(mover)
          else
            -- hit player
            player.hit_by(mover, row, col)
          end
          return
        else
          make_move(mover, move)
          return
        end
      end
    end
  end
end

---comment
M.enemy_move = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  local enemies = map.scan_buf()
  -- message.notify("enemies " .. vim.inspect(enemies))
  for _, enemy in ipairs(enemies) do
    M.move_closer_to(enemy, finalRow, finalCol)
    if enemy.hit_highlight then
      buffer.highlight_hit(enemy.row, enemy.col, enemy.hit_highlight, 400)
    end
    enemy.hit_highlight = nil
  end
end

return M
