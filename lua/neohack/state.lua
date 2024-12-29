--- the overall game
---

local utils = require("neohack.utils")

local default_attributes = {
  ---@type integer how far player can see
  view_distance = 10,
  ---@type number player ability to  dodge attacks
  dodge_skill = 0.5,
  ---@type number player ability to hit
  weapon_skill = 0.5,
  ---@type number player ability to search
  search_skill = 0.5,
  ---@type number player ability to sneak
  sneak_skill = 0.5,
  ---@type number player ability to fuse
  fuse_skill = 0.5,
  ---@type number player ability to eat
  eat_skill = 0.1,
  ---@type number player ability to deflect
  deflect_skill = 0.01,
}

local M = {
  --- the player state
  player = {
    ---@type boolean is player alive?
    alive = true,
    --- player health
    ---@type number
    health = 0,
    attributes = default_attributes,
    --- a stack of items, most recently picked up will be used
    ---@type Entity[]
    items = {},
    ---@type table<string, Entity> slot char to equipped item
    slots = {},
    --- list of dead bodies
    ---@type Entity[]
    bodies = {},
  },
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
}

M.slots = {
  head = "h",
  right_hand = "r",
  left_hand = "l",
  body = "b",
  feet = "f",
}

M.slot_name = function(char)
  for name, slot_char in pairs(M.slots) do
    if slot_char == char then
      return name
    end
  end
  return nil
end

--- Initialize the game state
M.init_state = function()
  M.player = {
    -- a stack of items, most recently picked up will be used
    health = 10,
    attributes = utils.table_deep_copy(default_attributes),
    items = {},
    slots = {},
    bodies = {},
  }
  M.prev_cursor = { row = 1, col = 1 }
  M.turn_counter = 0
  M.current_floor = 1
  -- keep corpse as that's from the previous game
end

return M
