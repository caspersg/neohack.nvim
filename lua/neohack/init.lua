--- neohack.nvim
---

local M = {
  game_bufnr = nil,
  state = nil,
  buf_next = {},
}

local namespace = vim.api.nvim_create_namespace("NeoHack")
local AutoCmdGroup = "NeoHackGameTick"

-- movements
local moves = {
  four = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "down", row = mover.row + 1, col = mover.col },
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
      { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  eight = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "upleft", row = mover.row - 1, col = mover.col - 1 },
      { dir = "upright", row = mover.row - 1, col = mover.col + 1 },
      { dir = "down", row = mover.row + 1, col = mover.col },
      { dir = "downleft", row = mover.row + 1, col = mover.col - 1 },
      { dir = "downright", row = mover.row + 1, col = mover.col + 1 },
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
      -- { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  jump = function(mover)
    return {
      { dir = "up", row = mover.row - 2, col = mover.col },
      { dir = "down", row = mover.row + 2, col = mover.col },
      { dir = "left", row = mover.row, col = mover.col - 2 },
      { dir = "right", row = mover.row, col = mover.col + 2 },
      { dir = "stay", row = mover.row, col = mover.col },
    }
  end,
  diag = function(mover)
    return {
      { dir = "upleft", row = mover.row - 1, col = mover.col - 1 },
      { dir = "upright", row = mover.row - 1, col = mover.col + 1 },
      { dir = "downleft", row = mover.row + 1, col = mover.col - 1 },
      { dir = "downright", row = mover.row + 1, col = mover.col + 1 },
    }
  end,
  sideways = function(mover)
    return {
      { dir = "left", row = mover.row, col = mover.col - 1 },
      { dir = "right", row = mover.row, col = mover.col + 1 },
    }
  end,
  vert = function(mover)
    return {
      { dir = "up", row = mover.row - 1, col = mover.col },
      { dir = "down", row = mover.row + 1, col = mover.col },
    }
  end,
  left = function(mover)
    return {
      { dir = "left", row = mover.row, col = mover.col - 1 },
    }
  end,
  right = function(mover)
    return {
      { dir = "right", row = mover.row, col = mover.col + 1 },
    }
  end,
}

-- characters
local item_defs = {
  ["$"] = {
    char = "$",
    name = "coin",
    damage = 0,
  },
  p = {
    char = "p",
    name = "pork sword",
    damage = 3,
  },
  u = {
    char = "u",
    name = "magnet",
    damage = 0,
  },
  ["!"] = {
    char = "!",
    name = "long sword",
    damage = 5,
  },
  l = {
    char = "l",
    name = "wooden leg",
    damage = 3,
  },
}

local terrain_defs = {
  ["#"] = {
    char = "#",
    name = "wall",
    damage = 0,
  },
  ["|"] = {
    char = "|",
    name = "pole",
    damage = 0,
  },
  ["_"] = {
    char = "_",
    name = "stick",
    damage = 1,
  },
  o = {
    char = "o",
    name = "small hole",
    damage = 1,
  },
  ["0"] = {
    char = "0",
    name = "snake pit",
    damage = 3,
  },
}

local enemy_defs = {
  s = {
    char = "s",
    name = "snake",
    health = 3,
    moves = moves.four,
    randomness = 0.3,
    damage = 1,
  },
  r = {
    char = "r",
    name = "rat",
    health = 1,
    moves = moves.eight,
    randomness = 0.8,
    damage = 1,
  },
  g = {
    char = "g",
    name = "goblin",
    health = 8,
    moves = moves.four,
    randomness = 0.2,
    damage = 2,
  },
  f = {
    char = "f",
    name = "frog",
    health = 1,
    moves = moves.jump,
    randomness = 0.4,
    damage = 1,
  },
  b = {
    char = "b",
    name = "bat",
    health = 2,
    moves = moves.diag,
    randomness = 0.9,
    damage = 1,
  },
  ["="] = {
    char = "=",
    name = "haunted log",
    health = 1,
    moves = moves.sideways,
    randomness = 0.0,
    damage = 1,
  },
  ["("] = {
    char = "(",
    name = "boom",
    health = 1,
    moves = moves.left,
    randomness = 0.0,
    damage = 1,
  },
  [")"] = {
    char = ")",
    name = "boom",
    health = 2,
    moves = moves.right,
    randomness = 0.0,
    damage = 1,
  },
  ['"'] = {
    char = '"',
    name = "spikes",
    health = 2,
    moves = moves.vert,
    randomness = 0.0,
    damage = 1,
  },
  ["."] = {
    char = ".",
    name = "ball",
    health = 2,
    moves = moves.diag,
    randomness = 0.5,
    damage = 0,
  },
  ["-"] = {
    char = "-",
    name = "laser",
    health = 1,
    moves = moves.right,
    randomness = 0.0,
    damage = 2,
  },
  A = {
    char = "A",
    name = "cheese wizzard",
    health = 11,
    moves = moves.diag,
    randomness = 0.9,
    damage = 3,
  },
}

local player = "@"
local dead = "X"
local floor = " "

M.manhattan_distance = function(r1, c1, r2, c2)
  return math.abs(r1 - r2) + math.abs(c1 - c2)
end

M.pick_random = function(defs)
  local keys = {}
  for key in pairs(defs) do
    table.insert(keys, key)
  end
  local random_key = keys[math.random(1, #keys)]
  local char = defs[random_key].char
  return char
end

M.pick_random_char = function()
  local char = floor
  if math.random() < 0.1 then
    char = M.pick_random(terrain_defs)
  elseif math.random() < 0.03 then
    char = M.pick_random(item_defs)
  elseif math.random() < 0.01 then
    char = M.pick_random(enemy_defs)
  end
  return char
end

M.update = function(event)
  -- add new enemies to enemy list
  for _, value in ipairs(M.find_enemies_in_buffer()) do
    table.insert(M.state.enemies, value)
  end

  -- remove extra @s
  local cRow, cCol = M.get_under_cursor()
  local lines = M.buf_next
  for row, line in ipairs(lines) do
    for col = 1, #line do
      local char = line:sub(col, col)
      if char == player and (cRow ~= row or cCol ~= col) then
        M.replace_char_at(row, col, floor)
      end
    end
  end
end

M.generate_new_map_sections = function()
  local row, col, curr = M.get_under_cursor()
  local new_section_generated = false

  -- Define the range within which to generate new map sections
  local range = 2
  local generateCount = 1

  local currentRows = #M.buf_next
  local currentCols = vim.fn.col("$")

  if (row + range) > currentRows then
    print("generating")
    new_section_generated = true

    for i = 1, generateCount do
      local line = ""
      for j = 1, currentCols do
        line = line .. M.pick_random_char()
      end
      table.insert(M.buf_next, line)
    end
  end

  if (col + range) > currentCols then
    new_section_generated = true
    local line_count = #M.buf_next
    for i = 1, line_count do
      local line = M.buf_next[i]
      for j = 1, generateCount do
        line = line .. M.pick_random_char()
      end
      M.buf_next[i] = line
    end
  end

  -- add generated enemies to enemy list
  if new_section_generated then
    for _, value in ipairs(M.find_enemies_in_buffer()) do
      table.insert(M.state.enemies, value)
    end
  end

  return new_section_generated
end

---comment
---@param mover any 1 indexed
---@param target any 1 indexed
---@return table sorted moves sorted by closest
M.moves_by_distance = function(mover, target)
  local moves_with_distances = {}
  for index, move in pairs(mover.moves(mover)) do
    local distance = M.manhattan_distance(move.row, move.col, target.row, target.col)
    table.insert(moves_with_distances, { dir = move.dir, row = move.row, col = move.col, dist = distance })
  end
  table.sort(moves_with_distances, function(a, b)
    return a.dist < b.dist
  end)
  return moves_with_distances
end

local function make_move(mover, move)
  local char = M.get_char_at(move.row, move.col)
  if char == floor and move.row > 0 and move.col > 0 then
    M.replace_char_at(mover.row, mover.col, floor)
    M.set_highlight(mover.row, mover.col, nil)

    M.replace_char_at(move.row, move.col, mover.char)
    M.set_highlight(move.row, move.col, "ErrorMsg")
    mover.row = move.row
    mover.col = move.col
  end
end

M.hit_by = function(by, damage, target)
  M.state.inventory.health = M.state.inventory.health - damage
  if M.state.inventory.health <= 0 then
    M.replace_char_at(target.row, target.col, dead)
    print("YOU DIED " .. M.get_inventory())
    M.end_game()
  else
    -- TODO: hit player highlight not working
    -- highlight is set, but cursor overrides it
    M.highlight_hit(target.row, target.col)
    print("Hurt by " .. by .. ". " .. M.get_inventory())
  end
end

---comment
---@param mover any 1 indexed
---@param target any 1 indexed
M.move_closer_to = function(index, mover, target)
  local moves = M.moves_by_distance(mover, target)
  -- print("moves " .. vim.inspect(moves))
  if math.random() < mover.randomness then
    -- randomly do a random move
    -- print("random move")
    make_move(mover, moves[math.random(#moves)])
  else
    for move_index, move in ipairs(moves) do
      local char = M.get_char_at(move.row, move.col)
      if char then
        -- print("move " .. mover.name .. " to '" .. char .. "' " .. vim.inspect(move))
        if char == player then
          -- hit player
          M.hit_by(mover.name .. index, mover.damage, target)
          return
        else
          make_move(mover, move)
          return
        end
      end
    end
  end
end

M.new_enemy = function(enemy_def, row, col)
  local enemy = {}
  for k, v in pairs(enemy_def) do
    enemy[k] = v
  end
  enemy.row = row
  enemy.col = col
  return enemy
end

M.find_enemies_in_buffer = function()
  local enemy_positions = {}
  local lines = M.buf_next
  for row, line in ipairs(lines) do
    for col = 1, #line do
      local char = line:sub(col, col)
      local enemy_def = enemy_defs[char]
      if enemy_def then
        local foundRow = M.get_enemy(row, col)
        if not foundRow then
          -- keep existing enemy record
          table.insert(enemy_positions, M.new_enemy(enemy_def, row, col))
        end
      end
    end
  end

  -- print("found enemies " .. vim.inspect(enemy_positions))
  return enemy_positions
end

---comment
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return integer|nil index
---@return unknown|nil enemy
M.get_enemy = function(row, col)
  for index, value in ipairs(M.state.enemies) do
    if value.row == row and value.col == col then
      -- print("got enemy " .. index .. " " .. vim.inspect(value))
      return index, value
    end
  end
  return nil, nil
  -- error("enemy not found at " .. row .. " " .. col)
end

---comment
---@param row integer 1 indexed
---@param col integer 1 indexed
---@return string|nil single char
M.get_char_at = function(row, col)
  local line = M.buf_next[row]
  if not line then
    return nil
  end
  local char = line:sub(col, col)
  local cursorRow, cursorCol = unpack(vim.api.nvim_win_get_cursor(0))
  cursorCol = cursorCol + 1
  if row == cursorRow and col == cursorCol then
    return player
  else
    return char
  end
end

--- get cursor position and char under cursor
---@return integer -- 1 indexed
---@return integer -- 1 indexed
---@return string -- single char
M.get_under_cursor = function()
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  col = col + 1
  local char_under_cursor = M.buf_next[row]:sub(col, col)
  -- print("on " .. row .. " " .. col .. " " .. char_under_cursor)
  return row, col, char_under_cursor
end

--- replace the char
---@param row integer 1 indexed
---@param col integer 1 indexed
---@param new_char string single char
M.replace_char_at = function(row, col, new_char)
  local line = M.buf_next[row]
  if line and col > 0 and col <= #line then
    M.buf_next[row] = line:sub(1, col - 1) .. new_char .. line:sub(col + 1)
  end
end

M.set_highlight = function(row, col, highlight)
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)
  if highlight then
    vim.defer_fn(function()
      -- print("hi " .. row .. " " .. col)
      vim.api.nvim_buf_add_highlight(0, namespace, highlight, row - 1, col - 1, col)
    end, 1)
  end
end

M.highlight_hit = function(row, col)
  M.set_highlight(row, col, "CurSearch")
  -- TODO: use custom highlight
  -- vim.api.nvim_buf_add_highlight(0, namespace, "NeoHackHit", row, col-1, col)
  -- Remove the virtual text after 500ms
  vim.defer_fn(function()
    vim.api.nvim_buf_clear_namespace(0, namespace, row - 1, row)
  end, 200)
end

M.move_prev_cursor = function()
  -- TODO: show the bouncing effect
  -- vim.defer_fn(function()
  vim.api.nvim_win_set_cursor(0, { M.state.prev_cursor.row, M.state.prev_cursor.col - 1 })
  -- end, 200)
end

M.get_weapon = function()
  local i = M.state.inventory
  for k, v in pairs(i.items) do
    if v > 0 then
      -- items are used for attacks
      i.items[k] = i.items[k] - 1
      return item_defs[k]
    end
  end
end

M.player_move = function(event)
  -- print("tick " .. vim.inspect(event))
  M.replace_char_at(M.state.prev_cursor.row, M.state.prev_cursor.col, floor)

  local row, col, curr = M.get_under_cursor()
  if item_defs[curr] then
    -- collect item
    local item = item_defs[curr]
    M.state.inventory.items[item.char] = (M.state.inventory.items[item.char] or 0) + 1
    M.replace_char_at(row, col, floor)
    print("Got a " .. item.name .. ". " .. M.get_inventory())
  elseif terrain_defs[curr] then
    local terrain = terrain_defs[curr]
    M.highlight_hit(row, col)
    -- bounce off terrain
    M.move_prev_cursor()
    if terrain.damage then
      M.hit_by(terrain.name, terrain.damage, { row = M.state.prev_cursor.row, col = M.state.prev_cursor.col })
    else
      print("Bumped a " .. terrain.name .. ". " .. M.get_inventory())
    end
  elseif enemy_defs[curr] then
    -- bounce off enemies unless you kill them
    local enemy_index, enemy = M.get_enemy(row, col)
    if enemy then
      local weapon = M.get_weapon() or { name = "slap", damage = 1 }
      enemy.health = enemy.health - weapon.damage
      if enemy.health <= 0 then
        M.replace_char_at(row, col, floor)
        table.remove(M.state.enemies, enemy_index)
        M.state.inventory.bodies[enemy.char] = (M.state.inventory.bodies[enemy.char] or 0) + 1
        print("Killed " .. enemy.name .. enemy_index .. " with a " .. weapon.name .. ". " .. M.get_inventory())
      else
        M.highlight_hit(row, col)
        M.move_prev_cursor()
        print("Hit " .. enemy.name .. enemy_index .. " with a " .. weapon.name .. ". " .. M.get_inventory())
      end
    end
  end

  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  M.state.prev_cursor = { row = prevRow, col = prevCol + 1 }
  M.replace_char_at(M.state.prev_cursor.row, M.state.prev_cursor.col, player)
end

M.enemy_move = function(event)
  -- get player again after hitting things
  local finalRow, finalCol = M.get_under_cursor()
  -- move enemies
  for index, enemy in ipairs(M.state.enemies) do
    M.move_closer_to(index, enemy, { row = finalRow, col = finalCol })
  end
end

M.read_buf = function()
  local bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  M.buf_next = lines
end

M.write_buf = function()
  local lines = M.buf_next
  local bufnr = vim.api.nvim_get_current_buf()
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
end

M.tick = function(event)
  -- vim.api.nvim_buf_add_highlight(0, vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", 0, 0, 10)
  M.read_buf()

  M.player_move(event)
  -- FIXME: enemy moves trigger a tick
  -- vim.defer_fn(function()
  M.enemy_move(event)
  -- end, 10)
  -- TODO: add back
  M.generate_new_map_sections()

  M.write_buf()
end

M.init_state = function()
  return {
    inventory = {
      items = {},
      health = 10,
      bodies = {},
    },
    prev_cursor = { row = 1, col = 1 },
    enemies = {},
  }
end

M.get_inventory = function()
  local i = M.state.inventory

  local parts = {}
  for k, v in pairs(i.bodies) do
    table.insert(parts, enemy_defs[k].name .. "=" .. tostring(v))
  end
  local bodies = table.concat(parts, " ")

  local items = {}
  for k, v in pairs(i.items) do
    table.insert(items, item_defs[k].name .. "=" .. tostring(v))
  end
  local items_str = table.concat(items, " ")
  return "health: " .. i.health .. ", items: " .. items_str .. ", bodies: " .. bodies
end

M.disable_buf_features = function()
  local bufnr = 0
  M.buf_settings = {
    syntax = vim.api.nvim_buf_get_option(bufnr, "syntax"),
    treesitter = require("nvim-treesitter.configs").get_module("highlight").enable,
    lsp = vim.lsp.get_clients(),
    filetype = vim.api.nvim_buf_get_option(bufnr, "filetype"),
    spell = vim.wo[bufnr].spell,
    hlsearch = vim.api.nvim_get_option("hlsearch"),
    wrap = vim.wo[bufnr].wrap,
    listchars = vim.o.listchars,
  }
  vim.api.nvim_buf_set_option(bufnr, "syntax", "OFF")
  require("nvim-treesitter.configs").setup({ highlight = { enable = false } })
  vim.lsp.stop_client(vim.lsp.get_clients())
  vim.api.nvim_buf_clear_namespace(bufnr, -1, 0, -1)

  vim.api.nvim_buf_set_option(M.game_bufnr, "filetype", "text")
  vim.api.nvim_buf_set_option(M.game_bufnr, "spell", false)
  vim.cmd("syntax off")
  vim.cmd.nohlsearch()
  vim.cmd("set nowrap")
  vim.cmd("LspStop")

  vim.o.listchars = ""
  -- vim.api.nvim_buf_clear_namespace(0, -1, 0, -1)
  -- M.highlight_hit(1, 1)
end

M.enable_buf_features = function()
  local bufnr = 0
  vim.api.nvim_buf_clear_namespace(0, namespace, 0, -1)

  if M.buf_settings then
    vim.api.nvim_buf_set_option(bufnr, "filetype", M.buf_settings.filetype)
    if M.buf_settings.syntax ~= "OFF" then
      vim.api.nvim_buf_set_option(bufnr, "syntax", M.buf_settings.syntax)
    end
    if M.buf_settings.treesitter then
      require("nvim-treesitter.configs").setup({ highlight = { enable = true } })
    end
    -- for _, client in pairs(M.buf_settings.lsp) do
    --   vim.lsp.buf_attach_client(bufnr, client.id)
    -- end
    vim.api.nvim_buf_set_option(bufnr, "spell", M.buf_settings.spell)
    if M.buf_settings.spell then
      vim.cmd("set spell")
    end
    if M.buf_settings.hlsearch then
      vim.cmd("set hlsearch")
    end
    if M.buf_settings.wrap then
      vim.cmd("set wrap")
    end
    vim.o.listchars = M.buf_settings.listchars

    -- TODO: need to reload buffer then LspRestart
    -- probably better to just kill the buffer
    if M.buf_settings.lsp then
      vim.defer_fn(function()
        vim.cmd("LspRestart")
      end, 5000)
    end
  end
end

M.start_game = function()
  if M.game_bufnr then
    M.end_game()
  end
  M.game_bufnr = vim.api.nvim_get_current_buf()
  M.state = M.init_state()
  M.read_buf()
  M.state.enemies = M.find_enemies_in_buffer()
  local group = vim.api.nvim_create_augroup(AutoCmdGroup, { clear = true })
  vim.api.nvim_create_autocmd({
    "CursorMoved",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
      M.tick(event)
    end,
  })

  vim.api.nvim_create_autocmd({
    "TextChanged",
    "TextChangedI",
  }, {
    group = group,
    buffer = 0,
    callback = function(event)
      M.update(event)
    end,
  })

  -- TODO: on buff enter, send cursor to player

  M.disable_buf_features()
  print("Start game " .. M.get_inventory())
end

function M.end_game()
  if M.game_bufnr then
    vim.api.nvim_clear_autocmds({ buffer = M.game_bufnr, group = AutoCmdGroup })
  end

  M.enable_buf_features()
end

--- setup the plugin
--- @param opts table: configuration options
M.setup = function(opts)
  -- vim.cmd("hi NeoHackHit ctermbg=Red guibg=Red")
  vim.api.nvim_set_hl(vim.api.nvim_create_namespace("NeoHack"), "NeoHackHit", { fg = "Red", bg = "Black" })
  vim.api.nvim_create_user_command(
    "StartGame",
    M.start_game,
    { nargs = 0, desc = "Start a NeoHack game with existing buffer" }
  )

  vim.api.nvim_create_user_command("EndGame", M.end_game, { nargs = 0, desc = "End the current NeoHack game" })
end

return M
