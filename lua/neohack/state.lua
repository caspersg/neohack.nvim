--- the overall game
---

local M = {
  --- the player's inventory
  inventory = {
    --- a stack of items, most recently picked up will be used
    items = {},
    --- player health
    health = 0,
    --- list of dead bodies
    bodies = {},
  },
  --- the previous cursor position
  prev_cursor = { row = 1, col = 1 },
  --- previous player corpse
  corpse = { row = nil, col = nil, items = {} },
  --- moves counter
  moves = 0,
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
  M.moves = 0
end

return M
