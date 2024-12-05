--- player stuff
---

local M = {
  alive = true,
}

local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")

M.player_move = function(event)
  -- print("tick " .. vim.inspect(event))
  buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.floor)

  local row, col, curr = buffer.get_under_cursor()
  if defs.item_defs[curr] then
    -- collect item
    local item = defs.item_defs[curr]
    state.inventory.items[item.char] = (state.inventory.items[item.char] or 0) + 1
    buffer.replace_char_at(row, col, defs.floor)
    print("Got a " .. item.name .. ". " .. M.get_inventory())
  elseif defs.terrain_defs[curr] then
    local terrain = defs.terrain_defs[curr]
    buffer.highlight_hit(row, col)
    -- bounce off terrain
    buffer.move_prev_cursor()
    if terrain.damage then
      M.hit_by(terrain.name, terrain.damage, { row = state.prev_cursor.row, col = state.prev_cursor.col })
    else
      print("Bumped a " .. terrain.name .. ". " .. M.get_inventory())
    end
  elseif defs.enemy_defs[curr] then
    -- bounce off enemies unless you kill them
    local enemy_index, enemy = state.get_enemy(row, col)
    if enemy then
      local weapon = M.get_weapon() or { name = "slap", damage = 1 }
      enemy.health = enemy.health - weapon.damage
      if enemy.health <= 0 then
        buffer.replace_char_at(row, col, defs.floor)
        table.remove(state.enemies, enemy_index)
        state.inventory.bodies[enemy.char] = (state.inventory.bodies[enemy.char] or 0) + 1
        print("Killed " .. enemy.name .. enemy_index .. " with a " .. weapon.name .. ". " .. M.get_inventory())
      else
        buffer.highlight_hit(row, col)
        buffer.move_prev_cursor()
        print("Hit " .. enemy.name .. enemy_index .. " with a " .. weapon.name .. ". " .. M.get_inventory())
      end
    end
  end

  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
  buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.player)
end

M.get_weapon = function()
  local i = state.inventory
  for k, v in pairs(i.items) do
    if v > 0 then
      -- items are used for attacks
      i.items[k] = i.items[k] - 1
      return defs.item_defs[k]
    end
  end
end

M.get_inventory = function()
  local i = state.inventory

  local parts = {}
  for k, v in pairs(i.bodies) do
    table.insert(parts, defs.enemy_defs[k].name .. "=" .. tostring(v))
  end
  local bodies = table.concat(parts, " ")

  local items = {}
  for k, v in pairs(i.items) do
    table.insert(items, defs.item_defs[k].name .. "=" .. tostring(v))
  end
  local items_str = table.concat(items, " ")
  return "health: " .. i.health .. ", items: " .. items_str .. ", bodies: " .. bodies
end

M.hit_by = function(by, damage, target)
  state.inventory.health = state.inventory.health - damage
  if state.inventory.health <= 0 then
    buffer.replace_char_at(target.row, target.col, defs.dead)
    print("YOU DIED " .. M.get_inventory())
    M.alive = false
  else
    -- TODO: hit player highlight not working
    -- highlight is set, but cursor overrides it
    buffer.highlight_hit(target.row, target.col)
    print("Hurt by " .. by .. ". " .. M.get_inventory())
  end
end

return M
