--- the overall game
---

local M = {
  --- the player state
  player = {},
  --- the previous cursor position
  prev_cursor = { row = 1, col = 1 },

  --- number of total turns / player moves
  ---@type integer
  turn_counter = 0,

  ---@type integer
  current_bufnr = nil,
  ---@type integer
  current_floor = nil,

  -- ---@type Entity[]
  -- deleted = nil,

  ---@type string[]
  inserted = {},

  ---@type integer[]
  insert_enter_start = {},

  --- previous player corpse
  corpse = {
    ---@type integer
    row = nil,
    ---@type integer
    col = nil,
    ---@type Entity[]
    items = {},
  },

  --- list of kills
  ---@type Entity[]
  bodies = {},
}

M.slot_types = {
  head = "h",
  right_hand = "r",
  left_hand = "l",
  body = "b",
  feet = "f",
}

M.slot_name = function(char)
  for name, slot_char in pairs(M.slot_types) do
    if slot_char == char then
      return name
    end
  end
  return nil
end

--- Initialize the game state
M.init_state = function(player)
  M.player = player
  M.prev_cursor = { row = 1, col = 1 }
  M.turn_counter = 0
  M.current_floor = 1
  -- keep corpse as that's from the previous game
end

return M
