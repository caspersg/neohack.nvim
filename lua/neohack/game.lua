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
local AutoCmdGroup = "NeoHackGameTick"
local group = vim.api.nvim_create_augroup(AutoCmdGroup, { clear = true })

M.copy_buffer = function()
  local current_bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(current_bufnr, 0, -1, false)
  local new_bufnr = vim.api.nvim_create_buf(false, false)
  vim.api.nvim_buf_set_lines(new_bufnr, 0, -1, false, lines)
  vim.api.nvim_set_current_buf(new_bufnr)
  return new_bufnr
end

M.start_game = function()
  if M.game_bufnr then
    M.end_game()
  end
  M.game_bufnr = M.copy_buffer()
  state.init_state()
  buffer.read_buf()
  state.enemies = map.find_enemies_in_buffer()
  M.lock_inventory = false
  player.alive = true

  vim.api.nvim_create_autocmd({
    "CursorMoved",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
      if not M.lock_inventory then
        -- print("tick")
        M.tick(event)
      else
        print("inv_locked")
      end
    end,
  })

  vim.api.nvim_create_autocmd({
    -- "TextChanged",
    "TextChangedI",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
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
      map.update(event)
    end,
  })

  -- TODO: on buff enter, send cursor to player

  -- buffer.disable_buf_features()
  print("Start game " .. player.get_inventory())
end

function M.end_game()
  if M.game_bufnr then
    vim.api.nvim_clear_autocmds({ buffer = M.game_bufnr, group = AutoCmdGroup })
  end

  -- buffer.enable_buf_features()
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
    buffer.set_highlight(move.row, move.col, "ErrorMsg")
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
        if char == defs.player then
          -- hit player
          player.hit_by(mover.name .. index, mover.damage, target)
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
  end
end

return M
