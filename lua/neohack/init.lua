--- neohack.nvim
---

local M = {
  game_bufnr = nil,
  state = nil,
}

local AutoCmdGroup = "NeoHackGameTick"

-- characters
local coin = "$"
local wall = "#"
local snake = "S"

M.get_under_cursor = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  local line = vim.api.nvim_get_current_line()
  local char_under_cursor = line:sub(col, col)
  -- print("on " .. row .. " " .. col .. " " .. char_under_cursor)
  return row, col, char_under_cursor
end

-- Function to replace the character under the cursor
M.replace_char_under_cursor = function(row, col, new_char)
  local line = vim.api.nvim_get_current_line()
  -- Replace the character at the cursor's position
  if col > 0 and col <= #line then
    line = line:sub(1, col - 1) .. new_char .. line:sub(col + 1)
    -- Update the line in the buffer
    vim.api.nvim_set_current_line(line)
  end
end

M.tick = function(event)
  -- print("tick " .. vim.inspect(event))
  local row, col, curr = M.get_under_cursor()
  if curr == coin then
    -- collect coin
    M.state.inventory.coins = M.state.inventory.coins + 1
    M.replace_char_under_cursor(row, col, " ")
    print("Got a coin. " .. M.get_inventory())
  elseif curr == wall then
    -- bounce off walls
    vim.api.nvim_win_set_cursor(0, M.state.prev_cursor_pos)
    print("Hit a wall. " .. M.get_inventory())
  elseif curr == snake then
    -- bounce off enemies unless you killed them
    M.state.enemies.snake.health = M.state.enemies.snake.health - 1
    if M.state.enemies.snake.health <= 0 then
      M.replace_char_under_cursor(row, col, " ")
      print("Killed a snake. " .. M.get_inventory())
    else
      vim.api.nvim_win_set_cursor(0, M.state.prev_cursor_pos)
      print("Hit a snake. " .. M.get_inventory())
    end
  end
  M.state.prev_cursor_pos = vim.api.nvim_win_get_cursor(0)
end

M.init_state = function()
  return {
    inventory = {
      coins = 0,
      health = 100,
    },
    prev_cursor_pos = { row = 1, col = 1 },
    enemies = {
      snake = {
        health = 5,
      },
    },
  }
end

M.get_inventory = function()
  return "health " .. M.state.inventory.health .. " coins " .. M.state.inventory.coins
end

M.start_game = function()
  if M.game_bufnr then
    M.end_game()
  end
  M.game_bufnr = vim.api.nvim_get_current_buf()
  M.state = M.init_state()
  local group = vim.api.nvim_create_augroup(AutoCmdGroup, { clear = true })
  vim.api.nvim_create_autocmd({
    "CursorMoved",
    -- for now only tick on cursor moved
    -- "TextChanged",
    -- "TextChangedI",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
      M.tick(event)
    end,
  })
  print("Start game " .. M.get_inventory())
end

function M.end_game()
  if M.game_bufnr then
    vim.api.nvim_clear_autocmds({ buffer = M.game_bufnr, group = AutoCmdGroup })
    print("End game")
  end
end

--- setup the plugin
--- @param opts table: configuration options
M.setup = function(opts)
  vim.api.nvim_create_user_command(
    "StartGame",
    M.start_game,
    { nargs = 0, desc = "Start a NeoHack game with existing buffer" }
  )

  vim.api.nvim_create_user_command("EndGame", M.end_game, { nargs = 0, desc = "End the current NeoHack game" })
end

return M
