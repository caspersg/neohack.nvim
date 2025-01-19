--- player inventory
---

local utils = require("neohack.utils")
local Def = require("neohack.def")
local state = require("neohack.state")
local message = require("neohack.message")
local buffer = require("neohack.buffer")
local constant_defs = require("neohack.constant_defs")

---@class Inventory
---@field parent Entity
---@field items Entity[]
---@field slots table<string, Entity>
local Inventory = {}
Inventory.__index = Inventory
Inventory.__name = "Inventory"

---comment
---@param parent Entity
---@return Inventory
function Inventory.new(parent)
  local instance = {
    parent = parent,

    --- a stack of items
    ---@type Entity[]
    items = {},

    ---@type table<string, Entity> slot char to equipped item
    slots = {},
  }
  setmetatable(instance, Inventory)
  return instance
end

function Inventory:inspect()
  return self:get_inventory()
end
function Inventory:attributes()
  return {}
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
---@return boolean
function Inventory:npc_pickup_off_floor(entity)
  if entity.movement.char == constant_defs.enemy_corpse and entity.type == Def.DefType.player then
    return false
  end
  return self:pickup_off_floor(entity)
end

---comment
---@param entity Entity
---@return boolean
function Inventory:pickup_off_floor(entity)
  if self:pickup(entity) then
    buffer.set_entity_at_cell(
      entity.movement.row,
      entity.movement.col,
      state.entity_generator.new_floor(entity.movement.row, entity.movement.col)
    )
    return true
  end
  return false
end

---comment
---@param entity Entity
function Inventory:pickup(entity)
  if entity.type == Def.DefType.item then
    table.insert(self.items, 1, entity)
    message.notify(self.parent.name, "got a", entity.name)
    return true
  else
    -- do nothing
    return false
  end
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
    if item.speak.spell then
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
    if self.items[i].movement.char == char then
      local entity = table.remove(self.items, i)
      -- TODO: deal with retrieve for action being too verbose
      message.notify(self.parent.name, "retrieved", entity.movement.char)
      return entity
    end
  end
  message.notify(self.parent.name("has no"), char, "to retrieve")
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
      message.notify(self.parent.name, "has no", name, "to retrieve")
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
  -- message.notify(self.parent.name,"retrieved", table.concat(indexes, " "))
  return items
end

---comment
---@return Entity[] all extracted items
function Inventory:extract_all()
  local items = self:get_items()
  for key, value in pairs(self.slots) do
    table.insert(items, value)
    self.slots[key] = nil
  end
  self.items = {}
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
    message.notify(self.parent.name, "wearing", items[1].name, "on", state.slot_name(slot))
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
    self:pickup(previous)
  end
end

---comment
---@param slot string
---@param get_attribute function<number>
---@param effectiveness number
---@return number
function Inventory:wear_effect(slot, get_attribute, effectiveness)
  --TODO: refactor this
  local item = self.slots[slot]
  return (get_attribute(item) or 0) * effectiveness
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
    if item then
      local item_name = item.name
      wearing = wearing .. name .. "=" .. item_name .. " "
    end
  end
  return wearing
end

---comment
---@return string
function Inventory:get_inventory()
  local items_str = self:get_inventory_item_with_index()
  return "wearing: " .. self:get_wearing() .. "\nitems:\n" .. items_str
end

---comment
---@param key string
---@param new_name string
---@return boolean
function Inventory:rename(key, new_name)
  --TODO: don't pull out
  local items = self:retrieve_items({ key })
  if not items then
    return false
  end
  local item = items[1]
  message.notify(self.parent.name, "renamed", item.name, "to", new_name)
  item.name = new_name
  self:pickup(item)
  return true
end

---comment
---@param keys string[]
function Inventory:look(keys)
  for i, key in ipairs(keys) do
    if key == "0" or key == "self" then
      message.notify(self.parent.name, "looked at self", self.parent:inspect())
      table.remove(keys, i)
    end
  end
  local items = self:retrieve_items(keys)
  if not items then
    return
  end
  for _, item in ipairs(items) do
    if item then
      self:pickup(item)
      message.notify(self.parent.name, "looked at", item:inspect())
    end
  end
end

---pilfer/loot items out of the inventory of another item
---@param key string
function Inventory:pilfer(key)
  local lootables = self:retrieve_items({ key })
  if not lootables then
    return
  end
  for _, lootable in ipairs(lootables) do
    if lootable then
      local extracted = ""
      local loot = lootable.inventory:extract_all()
      for _, item in ipairs(loot) do
        self:pickup(item)
        extracted = extracted .. item.name .. " "
      end
      self:pickup(lootable)
      if #loot > 0 then
        message.notify(self.parent.name, "took", extracted, "from", lootable.name)
      end
    end
  end
end

---comment
---@param key string
---@return boolean
function Inventory:drop(key)
  local items = self:retrieve_items({ key })
  if not items then
    return false
  end

  for _, item in ipairs(items) do
    local floor = self.parent.movement:find_floor(true)
    if not floor then
      message.notify(self.parent.name, "has no space to drop", item.name)
      return false
    end
    buffer.set_entity_at_cell(floor.movement.row, floor.movement.col, item)
    message.notify(self.parent.name, "dropped", item.name)
    return true
  end
  return false
end

function Inventory:fill_slots()
  local priority = {
    state.slot_types.right_hand,
    state.slot_types.left_hand,
    state.slot_types.body,
    state.slot_types.head,
    state.slot_types.feet,
  }
  for _, s in ipairs(priority) do
    if self.slots[s] == nil then
      -- empty slot
      if #self.items > 0 then
        -- so wear first item
        self:wear("1", s)
        return true
      end
    end
  end
  return false
end

return Inventory
