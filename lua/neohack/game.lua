--- the overall game
---

local M = {
  game_bufnr = nil,
  lock_inventory = false,
}

local defs = require("neohack.defs")
local player = require("neohack.player")
local map = require("neohack.map")
local buffer = require("neohack.buffer")
local state = require("neohack.state")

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
  M.lock_inventory = false
  player.alive = true

  buffer.set_autocmd(function()
    if not M.lock_inventory then
      -- print("tick")
      state.moves = state.moves + 1
      M.tick()
      map.update()
    else
      print("skipped tick")
    end
  end, function()
    M.lock_inventory = true
    -- using inventory happens outside the tick
    -- don't use cached buffer, manipulate the buf directly
    local row, col = unpack(vim.api.nvim_win_get_cursor(0))
    local line = vim.api.nvim_get_current_line()
    local char = line:sub(col, col)
    if char ~= defs.floor then
      local dropped = player.drop_item(char)
      if not dropped then
        -- not in inventory so overwrite it
        -- so force undo the entire change
        -- vim.api.nvim_input("<Esc>u") ends up eating the item
        -- vim.cmd("undo") -- activates cmp
        vim.cmd("normal! u")
        vim.cmd("normal! a") -- stay in insert
        print("Don't have a " .. char)
      end
    end
    M.lock_inventory = false
    map.update()
  end)

  -- TODO: on buff enter, send cursor to player

  buffer.setup_game_buffer()
  print("Start game " .. player.show_inventory())
end

function M.end_game()
  if M.game_bufnr then
    buffer.unset_autocmd()
    buffer.bufnr = nil
  end

  buffer.restore_original_settings()
end

M.tick = function()
  -- vim.api.nvim_buf_add_highlight(0, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  buffer.tick(function()
    player.player_move()
    -- FIXME: enemy moves trigger a tick
  end, function()
    M.enemy_move()
    if not player.alive then
      M.end_game()
    end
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
  -- print("moves " .. vim.inspect(moves))
  if math.random() < mover.randomness then
    -- randomly do a random move
    -- print("random move")
    make_move(mover, moves[math.random(#moves)])
  else
    for move_index, move in ipairs(moves) do
      local char = buffer.get_char_at(move.row, move.col)
      if char then
        -- print("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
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

M.enemy_move = function()
  -- get player again after hitting things
  local finalRow, finalCol = buffer.get_under_cursor()
  -- move enemies
  for index, enemy in ipairs(state.enemies) do
    M.move_closer_to(index, enemy, { row = finalRow, col = finalCol })
  end
end

return M
