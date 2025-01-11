local view_buffer = require("neohack.view_buffer")
local message = require("neohack.message")
local Def = require("neohack.def")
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

  table.insert(M.animations, {
    attacker = attacker,
    target = target,
  })
end

M.show_animations = function(get_entity_at_pos, callback)
  local total_animations = #M.animations
  local completed_animations = 0
  local function animation_completed()
    completed_animations = completed_animations + 1
    if completed_animations >= total_animations then
      message.debug("animations completed")
      callback()
      M.animations = {}
    end
  end

  for _, ani in ipairs(M.animations) do
    view_buffer.show_char_at_pos(ani.target.movement.row, ani.target.movement.col, ani.attacker.movement.char)
    view_buffer.show_char_at_pos(ani.attacker.movement.row, ani.attacker.movement.col, " ")
    -- message.debug("anmiate", ani.attacker.name, "hitting", ani.target.name)
    vim.defer_fn(function()
      -- target could be player, so get the original entity
      local original = get_entity_at_pos(ani.target.movement.row, ani.target.movement.col, true)
      view_buffer.show_char_at_pos(ani.target.movement.row, ani.target.movement.col, original.movement.char)
      view_buffer.show_char_at_pos(ani.attacker.movement.row, ani.attacker.movement.col, ani.attacker.movement.char)
      animation_completed()
    end, 200)
  end

  if #M.animations == 0 then
    animation_completed()
  end
end

return M
