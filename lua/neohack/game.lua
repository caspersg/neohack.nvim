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
local AutoCmdGroup = "NeoHackGameTick"
local group = vim.api.nvim_create_augroup(AutoCmdGroup, { clear = true })
local actions = require("neohack.actions")

M.start_game = function()
  if M.game_bufnr then
    M.end_game()
  end
  M.game_bufnr = buffer.copy_buffer()
  state.init_state()
  buffer.read_buf()
  local enemies, first_floor = map.scan_and_get_enemies()
  state.enemies = enemies
  buffer.set_cursor(first_floor.row, first_floor.col)
  player.alive = true
  vim.fn.setreg('"', "")

  M.add_handlers()

  local bufnr = buffer.setup_game_buffer()
  actions.setup(bufnr)
  message.notify("Start game " .. player.show_inventory())
end

M.add_handlers = function()
  M.add_moved_handlers()
  M.add_insert_handlers()
  M.add_change_handlers()
end

M.remove_handlers = function()
  vim.api.nvim_clear_autocmds({ group = AutoCmdGroup })
end

M.add_moved_handlers = function()
  vim.api.nvim_create_autocmd({
    "CursorMoved",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
      -- M.remove_handlers()
      message.notify("tick")
      state.moves = state.moves + 1
      M.tick(event)
      map.update()
      -- M.add_handlers()
    end,
  })
end

M.add_insert_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextChangedI",
  }, {
    group = group,
    buffer = 0,
    callback = function()
      -- M.remove_handlers()
      message.notify("insert")
      edits.handle_insert()
      map.update()
      -- M.add_handlers()
    end,
  })
end

M.add_change_handlers = function()
  vim.api.nvim_create_autocmd({
    "TextChanged",
  }, {
    group = group,
    buffer = 0,
    callback = function()
      -- M.remove_handlers()
      message.notify("changed")
      edits.handle_changed()
      -- M.add_handlers()
    end,
  })
end

M.end_game = function()
  if M.game_bufnr then
    vim.api.nvim_clear_autocmds({ buffer = M.game_bufnr, group = AutoCmdGroup })
  end

  buffer.restore_original_settings()
end

M.tick = function(event)
  -- vim.api.nvim_buf_add_highlight(0, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  buffer.tick(function()
    player.player_move(event)
    -- FIXME: enemy moves trigger a tick
    -- vim.defer_fn(function()
    M.enemy_move(event)
    if not player.alive then
      M.end_game()
    end
    -- end, 10)
    -- TODO: add back
    map.generate_new_map_sections()
  end)
end

local function make_move(mover, move)
  local char = buffer.get_char_at(move.row, move.col)
  if char == defs.floor and move.row > 0 and move.col > 0 then
    buffer.replace_char_at(mover.row, mover.col, defs.floor)
    buffer.set_highlight(mover.row, mover.col, nil)

    buffer.replace_char_at(move.row, move.col, mover.char)
    buffer.set_highlight(move.row, move.col, defs.enemy_highlight)
    mover.row = move.row
    mover.col = move.col
  end
end

---comment
---@param mover any 1 indexed
---@param target any 1 indexed
M.move_closer_to = function(index, mover, target)
  local moves = map.moves_by_distance(mover, target)
  -- message.notify("moves " .. vim.inspect(moves))
  if math.random() < mover.randomness then
    -- randomly do a random move
    -- message.notify("random move")
    make_move(mover, moves[math.random(#moves)])
  else
    for move_index, move in ipairs(moves) do
      local char = buffer.get_char_at(move.row, move.col)
      if char then
        -- message.notify("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
        -- invincible for a couple of moves
        if char == defs.player then
          if state.moves < 2 then
            player.dodge(mover, target)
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

M.enemy_move = function(event)
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  for index, enemy in ipairs(state.enemies) do
    M.move_closer_to(index, enemy, { row = finalRow, col = finalCol })
    if enemy.hit_highlight then
      buffer.highlight_hit(enemy.row, enemy.col, enemy.hit_highlight, 400)
    end
    enemy.hit_highlight = nil
  end
end

return M
