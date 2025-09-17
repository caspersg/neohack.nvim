--- the overall game
---

local M = {
  ---@type boolean is the game currently running
  running = false,

  ---@type boolean are there any updates that require rendering
  update = false,

  ---@type boolean if entities will move on a timer. if false moves only occur after player move.
  realtime = false,
  ---@type number time in ms between moves
  tick_ms = 500,

  --- map size
  rows = 0,
  cols = 0,

  --- the player entity
  ---@type Player
  player = nil,
  --- the previous cursor position
  prev_cursor = { row = 1, col = 1 },

  --- number of total turns / player moves
  ---@type integer
  turn_counter = 0,

  ---@type integer
  current_level = nil,

  -- ---@type Entity[]
  -- deleted = nil,

  ---@type string[]
  inserted = {},

  ---@type integer[]
  insert_enter_start = {},

  --- list of kills
  ---@type Entity[]
  bodies = {},

  entity_generator = {
    ---@type function<Entity>
    new_floor = nil,
    ---@type function<Entity>
    new_entity_from_char = nil,
  },

  ---returns enemies, items
  ---@type function<Entity[],Entity[]>
  scan_area = nil,

  -- show debug messages
  ---@type boolean
  debug = false,

  -- show trace messages
  ---@type boolean
  trace = false,

  ---@type boolean if currently animating, don't do a tick
  animating = false,

  ---@type boolean if animations are enabled at all
  animations_enabled = true,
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
---comment
---@param player Player
M.init_state = function(player)
  M.player = player
  M.prev_cursor = { row = 1, col = 1 }
  M.turn_counter = 0
  M.current_level = 1
  -- keep corpse as that's from the previous game
end

return M
