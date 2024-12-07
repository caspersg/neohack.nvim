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
  -- if we're not writing @s then this isn't needed
  -- it removes dropped items too
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.floor)

  local row, col, curr = buffer.get_under_cursor()
  local item = defs.item_defs[curr]
  if row == state.corpse.row and col == state.corpse.col then
    for _, value in ipairs(state.corpse.items) do
      table.insert(state.inventory.items, value)
    end
    buffer.replace_char_at(row, col, defs.floor)
    print("Got your corpse. " .. M.get_inventory())
  elseif item and item.health then
    state.inventory.health = state.inventory.health + item.health
    buffer.replace_char_at(row, col, defs.floor)
    print("Ate a " .. item.name .. ". " .. M.get_inventory())
  elseif item then
    -- collect item
    table.insert(state.inventory.items, item.char)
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
  -- TODO: do we need to mark the player?
  -- mark the player position
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.player)
end

M.get_weapon = function()
  local char = table.remove(state.inventory.items)
  return defs.item_defs[char]
end

M.get_inventory = function()
  local i = state.inventory

  local parts = {}
  for k, v in pairs(i.bodies) do
    table.insert(parts, defs.enemy_defs[k].name .. "=" .. tostring(v))
  end
  local bodies = table.concat(parts, " ")
  local items_str = table.concat(i.items, "")
  return "health: " .. i.health .. ", items: " .. items_str .. ", bodies: " .. bodies
end

---drop the oldest item that matches char
---@param char any
M.drop_item = function(char)
  for i = #state.inventory.items, 1, -1 do
    if state.inventory.items[i] == char then
      table.remove(state.inventory.items, i)
      print("Dropped " .. char)
      return char
    end
  end
  return nil
end

M.hit_by = function(by, damage, target)
  state.inventory.health = state.inventory.health - damage
  if state.inventory.health <= 0 then
    buffer.replace_char_at(target.row, target.col, defs.corpse)
    print("YOU DIED " .. M.get_inventory())
    M.alive = false
    state.corpse = { row = target.row, col = target.col, items = state.inventory.items }
  else
    -- TODO: hit player highlight not working
    -- highlight is set, but cursor overrides it
    buffer.highlight_hit(target.row, target.col)
    print("Hurt by " .. by .. ". " .. M.get_inventory())
  end
end

return M
