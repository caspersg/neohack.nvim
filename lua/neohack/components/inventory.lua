--- player inventory
---

local utils = require("neohack.utils")
local Def = require("neohack.def")
local state = require("neohack.state")
local message = require("neohack.message")
local constant_defs = require("neohack.constant_defs")

---@class Inventory
---@field items Entity[]
---@field slots table<string, Entity>
local Inventory = {}
Inventory.__index = Inventory
Inventory.__name = "Inventory"
function Inventory.new()
  local instance = {

    --- a stack of items
    ---@type Entity[]
    items = {},

    ---@type table<string, Entity> slot char to equipped item
    slots = {},
  }
  setmetatable(instance, Inventory)
  return instance
end

---comment
---@return Entity[]
function Inventory:get_items()
  return self.items
end

---comment
---@param entity Entity
---@return boolean
function Inventory:can_pickup(entity)
  return entity.type == Def.DefType.item or entity.type == Def.DefType.floor
end

---comment
---@param entity Entity
function Inventory:pickup(entity)
  if entity.char == constant_defs.player_corpse then
    self:pickup_player_corpse()
  elseif entity.type == Def.DefType.item then
    self:pickup_item(entity)
  else
    -- do nothing
  end
end

--- collect items from your corpse
function Inventory:pickup_player_corpse()
  for _, value in ipairs(state.corpse.items) do
    table.insert(self.items, value)
  end
  state.corpse = { row = nil, col = nil, items = {} }
  message.notify("Got your corpse.")
end

--- pick up item
---@param item Entity
function Inventory:pickup_item(item)
  table.insert(self.items, 1, item)
  message.notify("Got a " .. item.name)
end

---comment
---@return string
function Inventory:get_inventory_item_with_index()
  local items_str = ""
  for index, item in pairs(self.items) do
    items_str = items_str .. index .. ":" .. item.name .. "\n"
  end
  return items_str
end

---comment
---comment
---@return Entity[]
function Inventory:get_spell_items()
  local spells = {}
  for _, item in pairs(self.items) do
    if item.inscription then
      table.insert(spells, item)
    end
  end
  return spells
end

---drop the oldest item that matches char
---@param char string
---@return Entity?
function Inventory:retrieve_item_char(char)
  for i = #self.items, 1, -1 do
    if self.items[i].char == char then
      local entity = table.remove(self.items, i)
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
function Inventory:retrieve_items(keys)
  local items = {}
  local indexes = {}
  for _, name in ipairs(keys) do
    local found = false
    local index = utils.string_to_int(name)
    if index then
      table.insert(items, self.items[index])
      table.insert(indexes, index)
      found = true
    else
      for i, v in ipairs(self.items) do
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
    table.remove(self.items, index)
  end
  -- message.notify("Retrieved " .. table.concat(indexes, " "))
  return items
end

function Inventory:_wield(key, slot)
  if key == "0" or key == "nothing" then
    self.slots[slot] = nil
    return
  end
  local items = self:retrieve_items({ key })
  if items and items[1] then
    self.slots[slot] = items[1]
    message.notify("Wearing " .. items[1].name .. " on " .. state.slot_name(slot))
  else
    return
  end
end

---comment
---@param key string
---@param slot string either short or long, eg h or head
function Inventory:wear(key, slot)
  -- unwear the current item
  if #slot > 1 then
    -- handle slot name
    slot = state.slot_types[slot]
  end
  local previous = self.slots[slot]

  self:_wield(key, slot)
  -- pickup old after wielding new, to maintain order
  if previous then
    self:pickup_item(previous)
  end
end

---comment
---@param slot string
---@param attribute string
---@param effectiveness number
---@return number
function Inventory:wear_effect(slot, attribute, effectiveness)
  local item = self.slots[slot]
  return (item and item[attribute] or 0) * effectiveness
end

---comment
---@return Entity
function Inventory:get_weapon()
  return self.slots[state.slot_types.right_hand]
end

---comment
---@return string
function Inventory:get_wearing()
  local wearing = ""
  for name, char in utils.sorted_pairs(state.slot_types) do
    local item = self.slots[char]
    local item_name = item and item.name or ""
    wearing = wearing .. name .. ":" .. item_name .. " "
  end
  return wearing
end

---comment
---@return string
function Inventory:get_inventory()
  local items_str = self:get_inventory_item_with_index()
  return "wearing: " .. self:get_wearing() .. "\nitems:\n" .. items_str
end

return Inventory
