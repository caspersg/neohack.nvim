--- the overall game
---

local M = {
  --- the player's inventory
  inventory = {
    --- player health
    ---@type number
    health = 0,
    --- a stack of items, most recently picked up will be used
    ---@type Entity[]
    items = {},
    ---@type Entity
    weapon_slot = nil,
    --- list of dead bodies
    ---@type Entity[]
    bodies = {},
  },
  --- the previous cursor position
  prev_cursor = { row = 1, col = 1 },
  --- previous player corpse
  corpse = {
    ---@type integer
    row = nil,
    ---@type integer
    col = nil,
    ---@type Entity[]
    items = {},
  },
  --- moves counter
  ---@type integer
  move_counter = 0,
}

--- Initialize the game state
M.init_state = function()
  M.inventory = {
    -- a stack of items, most recently picked up will be used
    items = {},
    health = 10,
    bodies = {},
  }
  M.prev_cursor = { row = 1, col = 1 }
  M.move_counter = 0
end

return M
