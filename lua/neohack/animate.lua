local view_buffer = require("neohack.view_buffer")
local message = require("neohack.message")
local utils = require("neohack.utils")
local M = {
  animations = {},
}

---comment
---@param attacker Entity
---@param target Entity
M.attack = function(attacker, target)
  -- view_buffer.show_char_at_pos(target.movement.row, target.movement.col, attacker.movement.char)
  -- message.notify(attacker.name, "hitting", target.name)
  --
  -- utils.sleep(0.5)
  -- vim.defer_fn(function()
  --   view_buffer.show_char_at_pos(target.movement.row, target.movement.col, target.movement.char)
  -- end, 800)
  -- error("hittttt")

  -- table.insert(M.animations, {
  --   attacker = attacker,
  --   target = target,
  -- })
end

M.show_animations = function()
  -- for _, ani in ipairs(M.animations) do
  --   vim.schedule(function()
  --     view_buffer.show_char_at_pos(ani.target.movement.row, ani.target.movement.col, ani.attacker.movement.char)
  --     message.notify(ani.attacker.name, "hitting", ani.target.name)
  --     vim.defer_fn(function()
  --       view_buffer.show_char_at_pos(ani.target.movement.row, ani.target.movement.col, ani.target.movement.char)
  --     end, 500)
  --   end)
  -- end
  -- M.animations = {}
end

return M
