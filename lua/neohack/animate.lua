local Def = require("neohack.def")
local state = require("neohack.state")
local api = require("neohack.api")
local constant_defs = require("neohack.constant_defs")

---@class Animation
---@field attacker Entity
---@field target Entity

local M = {
  ---@type Animation[]
  animations = {},
  cursor_bounce = nil,
}

---comment
---@param attacker Entity
---@param target Entity
M.attack = function(attacker, target)
  -- api.render.write_pos(target.movement.row, target.movement.col, attacker.movement.char)
  -- message.notify(attacker.name, "hitting", target.name)
  --
  -- utils.sleep(0.5)
  -- api.async.defer(function()
  --   api.render.write_pos(target.movement.row, target.movement.col, target.movement.char)
  -- end, 800)
  -- error("hittttt")

  if state.animations_enabled then
    -- table.insert(M.animations, {
    --   attacker = attacker,
    --   target = target,
    -- })
  end
end

M.bounce_cursor = function(fromRow, fromCol, toRow, toCol)
  M.cursor_bounce = {
    from = { row = fromRow, col = fromCol },
    to = { row = toRow, col = toCol },
  }
end

M.show_time = 200

---comment
---@param animation Animation
---@param get_entity_at_pos function
---@param animation_completed function
M.attack_animation = function(animation, get_entity_at_pos, animation_completed)
  local attacker = animation.attacker
  local target = animation.target
  local target_row = target.movement.row
  local target_col = target.movement.col
  local attacker_row = attacker.movement.row
  local attacker_col = attacker.movement.col

  if attacker.type ~= Def.DefType.player then
    api.render.write_pos(target_row, target_col, attacker.movement.char)
    api.render.write_pos(attacker_row, attacker_col, constant_defs.floor_char)
  end
  if attacker.combat.hit_highlight then
    -- view_buffer.highlight_hit(target_row, target_col, attacker.combat.hit_highlight, M.show_time)
    api.render.set_highlight(target_row, target_col, attacker.combat.hit_highlight)
  end
  attacker.combat.hit_highlight = nil

  -- message.debug("anmiate", ani.attacker.name, "hitting", ani.target.name)
  api.async.defer(function()
    -- target could be player, so get the original entity
    local original_target = get_entity_at_pos(target_row, target_col, true)
    local original_attacker = get_entity_at_pos(attacker_row, attacker_col, true)

    api.render.write_pos(target_row, target_col, original_target.movement.char)
    api.render.write_pos(attacker_row, attacker_col, original_attacker.movement.char)
    target.combat.hit_highlight = nil
    animation_completed()
  end, M.show_time)
end

---comment
---@param get_entity_at_pos function
---@param callback function
M.show_animations = function(get_entity_at_pos, callback)
  local total_animations = #M.animations
  local completed_animations = 0
  local function animation_completed()
    completed_animations = completed_animations + 1
    if completed_animations >= total_animations then
      -- message.debug("animations completed")
      callback()
      M.animations = {}
    end
  end

  for _, ani in ipairs(M.animations) do
    if ani.attacker.movement.visible then
      M.attack_animation(ani, get_entity_at_pos, animation_completed)
    else
      animation_completed()
    end
  end

  if M.cursor_bounce then
    local from = M.cursor_bounce.from
    local to = M.cursor_bounce.to
    api.cursor.animate(from.row, from.col, to.row, to.col)
    api.async.defer(function()
      api.cursor.animate(to.row, to.col, from.row, from.col)
      M.cursor_bounce = nil
    end, 100)
  end

  if #M.animations == 0 then
    animation_completed()
  end
end

return M
