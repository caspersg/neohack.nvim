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

M.start_game = function()
  if M.game_bufnr then
    M.end_game()
  end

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

M.handle_moved = function()
  -- message.notify("tick")
  if player.is_dead() then
    M.end_game()
  end
  state.moves = state.moves + 1
  M.tick()
end

M.handle_insert = function()
  if player.is_dead() then
    M.end_game()
  end
  local char = vim.api.nvim_get_vvar("char")
  edits.handle_insert(char)
end

M.handle_changed = function()
  if player.is_dead() then
    M.end_game()
  end
  -- message.notify("changed")
  edits.handle_changed()
end

M.handle_yanked = function()
  -- message.notify("yanked")
  edits.handle_yanked()
end

M.end_game = function()
  map.all_visible()
  buffer.remove_handlers()
  buffer.handle_move = nil
  buffer.handle_insert = nil
  buffer.handle_changed = nil
  buffer.handle_yanked = nil
  buffer.restore_original_settings()
end

M.tick = function()
  -- vim.api.nvim_buf_add_highlight(0, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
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

local function make_move(mover, move)
  local char = buffer.get_char_at(move.row, move.col)
  if char == defs.floor and move.row > 0 and move.col > 0 then
    -- message.notify("making move " .. vim.inspect(mover) .. " " .. vim.inspect(move))
    buffer.replace_char_at(mover.row, mover.col, { char = defs.floor })
    buffer.set_highlight(mover.row, mover.col, nil)

    buffer.replace_char_at(move.row, move.col, mover)
    -- TODO: without this it leaves a hit to the enemy location
    if move.visible then
      buffer.set_highlight(move.row, move.col, defs.enemy_highlight)
    end
    mover.row = move.row
    mover.col = move.col
  else
    -- message.notify("can't move to " .. vim.inspect(mover) .. " " .. vim.inspect(move))
  end
end

---comment
---@param mover any 1 indexed
---@param target any 1 indexed
M.move_closer_to = function(mover, target)
  local moves = map.moves_by_distance(mover, target)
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
          if state.moves < 2 then
            player.dodge(mover)
          else
            -- hit player
            player.hit_by(mover, target)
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

M.enemy_move = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  local enemies = map.scan_buf()
  -- message.notify("enemies " .. vim.inspect(enemies))
  for _, enemy in ipairs(enemies) do
    M.move_closer_to(enemy, { row = finalRow, col = finalCol })
    if enemy.hit_highlight then
      buffer.highlight_hit(enemy.row, enemy.col, enemy.hit_highlight, 400)
    end
    enemy.hit_highlight = nil
  end
end

return M
