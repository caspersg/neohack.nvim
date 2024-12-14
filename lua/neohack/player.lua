--- player stuff
---

local M = {
  alive = true,
  view_distance = 10,
}

local defs = require("neohack.defs")
local buffer = require("neohack.buffer")
local state = require("neohack.state")
local message = require("neohack.message")

---comment
---@return boolean
M.is_dead = function()
  return not M.alive or state.inventory.health <= 0
end

---comment
M.player_move = function()
  -- message.notify("tick " .. vim.inspect(event))
  -- if we're not writing @s then this isn't needed
  -- it removes dropped items too
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.floor)

  local row, col, curr = buffer.get_under_cursor()
  if row == state.corpse.row and col == state.corpse.col then
    -- delete to pickup
    -- M.hit_corpse(row, col)
  elseif defs.item_defs[curr] or curr == defs.enemy_corpse then
    -- delete to pickup
    -- M.hit_item(row, col, defs.item_defs[curr])
  elseif defs.enemy_defs[curr] then
    M.hit_enemy(row, col)
  elseif defs.terrain_defs[curr] then
    local terrain = defs.terrain_defs[curr]
    M.hit_terrain(row, col, terrain)
  elseif curr == defs.floor then
    -- do nothing
  else -- assume other characters are terrain
    M.hit_terrain(row, col, defs.new_unknown(row, col, curr))
  end

  local prevRow, prevCol = unpack(vim.api.nvim_win_get_cursor(0))
  state.prev_cursor = { row = prevRow, col = prevCol + 1 }
  -- TODO: do we need to mark the player?
  -- mark the player position
  -- buffer.replace_char_at(state.prev_cursor.row, state.prev_cursor.col, defs.player)
end

---comment
---@param char string
---@return boolean
M.can_pickup = function(char)
  return not defs.item_defs[char] and char ~= defs.floor and char ~= defs.player_corpse and char ~= defs.enemy_corpse
end

---comment
---@param char string
M.pickup = function(char)
  local item = defs.item_defs[char]
  if char == defs.player_corpse then
    M.hit_player_corpse()
  elseif char == defs.enemy_corpse then
    M.hit_enemy_corpse()
  elseif item then
    M.hit_item(item)
  end
end

--- collect items from your corpse
M.hit_player_corpse = function()
  for _, value in ipairs(state.corpse.items) do
    table.insert(state.inventory.items, value)
  end
  message.notify("Got your corpse. " .. M.show_inventory())
end

---comment
M.hit_enemy_corpse = function()
  if math.random() < 0.5 then
    local char = defs.new_random_of_type(defs.item_defs)
    M.hit_item(defs.item_defs[char])
  else
    message.notify("Empty corpse.")
  end
end

--- eat health immediately, or pick up item
---@param item Entity
M.hit_item = function(item)
  if item.health then
    state.inventory.health = state.inventory.health + item.health
    message.notify("Ate a " .. item.name .. ". " .. M.show_inventory())
  else
    table.insert(state.inventory.items, 1, item.char)
    message.notify("Got a " .. item.name .. ". " .. M.show_inventory())
  end
end

--- bounce off enemies, unless you kill them
---@param row integer
---@param col integer
M.hit_enemy = function(row, col)
  local thing = buffer.get_thing_at(row, col)
  local enemy = thing and defs.enemy_defs[thing.char]
  if enemy then
    local weapon = M.use_weapon() or defs.slap
    if math.random() > weapon.hit_rate then
      buffer.move_prev_cursor()
      enemy.hit_highlight = defs.missing_highlight
      -- buffer.highlight_hit(row, col, defs.missing_highlight, 400)
      message.notify("Missed " .. enemy.name .. ". " .. M.show_inventory())
    else
      enemy.health = enemy.health - weapon.damage
      if enemy.health <= 0 then
        state.inventory.bodies[enemy.char] = (state.inventory.bodies[enemy.char] or 0) + 1
        message.notify("Killed " .. enemy.name .. " with a " .. weapon.name .. ". " .. M.show_inventory())
        enemy.char = defs.enemy_corpse
        -- buffer.set_entity_at_cell(row, col, { char = defs.enemy_corpse })
      else
        enemy.hit_highlight = defs.hitting_highlight
        -- buffer.highlight_hit(row, col, defs.hitting_highlight, 400)
        buffer.move_prev_cursor()
        message.notify("Hit " .. enemy.name .. " with a " .. weapon.name .. ". " .. M.show_inventory())
      end
    end
  end
end

--- bounce off terrain, optionally take damage
---@param row integer
---@param col integer
---@param terrain Entity
M.hit_terrain = function(row, col, terrain)
  buffer.highlight_hit(row, col, defs.hitting_highlight, 150)
  -- bounce off terrain
  buffer.move_prev_cursor()
  if terrain.damage then
    M.hit_by(terrain, state.prev_cursor.row, state.prev_cursor.col)
  else
    message.notify("Bumped a " .. terrain.name .. ". " .. M.show_inventory())
  end
end

---comment
---@return Def
M.peek_weapon = function()
  local char = state.inventory.items[1]
  return defs.item_defs[char]
end

---comment
---@return Def
M.use_weapon = function()
  local char = table.remove(state.inventory.items, 1)
  return defs.item_defs[char]
end

---comment
---@return string
M.show_inventory = function()
  local i = state.inventory

  local parts = {}
  for k, v in pairs(i.bodies) do
    table.insert(parts, defs.enemy_defs[k].name .. "=" .. tostring(v))
  end
  local bodies = table.concat(parts, " ")
  local items_str = ""
  for _, v in pairs(i.items) do
    items_str = items_str .. defs.item_defs[v].name
  end
  return "health: " .. i.health .. ", items: " .. items_str .. ", bodies: " .. bodies
end

---drop the oldest item that matches char
---@param char string
---@return Entity?
M.drop_item = function(char)
  for i = #state.inventory.items, 1, -1 do
    if state.inventory.items[i].char == char then
      local entity = table.remove(state.inventory.items, i)
      message.notify("Dropped " .. char .. ". " .. M.show_inventory())
      return entity
    end
  end
  return nil
end

---comment
---@param mover Entity
M.dodge = function(mover)
  message.notify("Dodged " .. mover.name .. ". " .. M.show_inventory())
end

--- player was hit by something
---@param attacker Entity
---@param row integer
---@param col integer
M.hit_by = function(attacker, row, col)
  if math.random() < defs.dodge_rate then
    buffer.highlight_cursor(defs.cursor_dodge_highlight)
    M.dodge(attacker)
  else
    state.inventory.health = state.inventory.health - attacker.damage
    if state.inventory.health <= 0 then
      -- TODO: fix not ending game when we die
      M.alive = false
      message.notify("YOU DIED " .. M.show_inventory())
      state.corpse = { row = row, col = col, items = state.inventory.items }
      buffer.set_entity_at_cell(row, col, defs.new_player_corpse(row, col))
    else
      -- TODO: hit player highlight not working
      -- highlight is set, but cursor overrides it
      buffer.highlight_cursor(defs.cursor_hit_highlight)
      buffer.highlight_hit(attacker.row, attacker.col, defs.hit_by_highlight, 200)
      message.notify("Hurt by " .. attacker.name .. ". " .. M.show_inventory())
    end
  end
end

return M
