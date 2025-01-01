--- player inventory
---

local utils = require("neohack.utils")
local Def = require("neohack.def")
local defs = require("neohack.defs")
local state = require("neohack.state")
local message = require("neohack.message")

local M = {}

---comment
---@param entity Entity
---@return boolean
M.can_pickup = function(entity)
  return entity.type == Def.DefType.item or entity.type == Def.DefType.floor
end

---comment
---@param entity Entity
M.pickup = function(entity)
  if entity.char == defs.player_corpse then
    M.pickup_player_corpse()
  elseif entity.type == Def.DefType.item then
    M.pickup_item(entity)
  else
    -- do nothing
  end
end

--- collect items from your corpse
M.pickup_player_corpse = function()
  for _, value in ipairs(state.corpse.items) do
    table.insert(state.player.items, value)
  end
  state.corpse = { row = nil, col = nil, items = {} }
  message.notify("Got your corpse.")
end

--- pick up item
---@param item Entity
M.pickup_item = function(item)
  table.insert(state.player.items, 1, item)
  message.notify("Got a " .. item.name)
end

---comment
---@return string
M.get_inventory_item_with_index = function()
  local items_str = ""
  for index, item in pairs(state.player.items) do
    items_str = items_str .. index .. ":" .. item.name .. "\n"
  end
  return items_str
end

---comment
---comment
---@return Entity[]
M.get_spell_items = function()
  local spells = {}
  for _, item in pairs(state.player.items) do
    if item.inscription then
      table.insert(spells, item)
    end
  end
  return spells
end

---drop the oldest item that matches char
---@param char string
---@return Entity?
M.retrieve_item_char = function(char)
  for i = #state.player.items, 1, -1 do
    if state.player.items[i].char == char then
      local entity = table.remove(state.player.items, i)
      -- TODO: deal with retrieve for action being too verbose
      message.notify("Retrieved " .. entity.char)
      return entity
    end
  end
  message.notify("No " .. char .. " to retrieve")
  return nil
end

---get the named item out of inventory
---@param keys string[] names or indexes
---@return Entity[]?
M.retrieve_items = function(keys)
  local items = {}
  local indexes = {}
  for _, name in ipairs(keys) do
    local found = false
    local index = utils.string_to_int(name)
    if index then
      table.insert(items, state.player.items[index])
      table.insert(indexes, index)
      found = true
    else
      for i, v in ipairs(state.player.items) do
        if v.name == name then
          -- matches first found
          table.insert(items, v)
          table.insert(indexes, i)
          found = true
          break
        end
      end
    end
    if not found then
      message.notify("No " .. name .. " to retrieve")
      -- get all or nothing
      return nil
    end
  end

  -- highest index first, so they all get removed
  table.sort(indexes, function(a, b)
    return a > b
  end)
  for _, index in ipairs(indexes) do
    table.remove(state.player.items, index)
  end
  -- message.notify("Retrieved " .. table.concat(indexes, " "))
  return items
end

return M
