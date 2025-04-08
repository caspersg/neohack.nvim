--- making decisions Entity AI
---

local Def = require("neohack.def")
local message = require("neohack.message")
local state = require("neohack.state")
local constant_defs = require("neohack.constant_defs")
local Move = require("neohack.move")
local utils = require("neohack.utils")

---@class Decision
---@field parent Entity
local Decision = {}
Decision.__index = Decision
Decision.__name = "Decision"

---comment
---@param parent Entity
---@param randomness number
---@return Decision
function Decision.new(parent, randomness)
  local instance = {
    parent = parent,
  }
  parent.attributes.randomness = randomness
  setmetatable(instance, Decision)
  return instance
end

function Decision:inspect()
  return "randomness=" .. (self.parent.attributes.randomness or "")
end
function Decision:attributes()
  return {
    randomness = self.parent.attributes.randomness,
  }
end

---comment
---@param visible_targets Entity[]
function Decision:find_target(visible_targets)
  --keep existing target, until not visible
  --TODO: or on a timer?

  local old_target = self.parent.attributes.target
  if old_target then
    for _, entity in ipairs(visible_targets) do
      if entity == old_target then
        if self.parent.vision:can_see(entity) then
          return old_target
        else
          message.debug(self.parent.name, "cannot see old target", old_target.name)
        end
      end
    end
  end

  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.player and entity ~= self.parent and self.parent.vision:can_see(entity) then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.friend and entity ~= self.parent and self.parent.vision:can_see(entity) then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.item and entity ~= self.parent and self.parent.vision:can_see(entity) then
      return entity
    end
  end
  return nil
end

---comment
---@param visible_targets Entity[]
---@return boolean
function Decision:choose_target(visible_targets)
  local targets = ""
  for _, entity in ipairs(visible_targets) do
    targets = targets .. entity.name .. " "
  end
  -- message.notify(self.parent.name, "available targets", targets)

  local target = self:find_target(visible_targets)
  self.parent.attributes.target = target
  if target then
    message.debug(self.parent.name, "targeting", target.name)
    return true
  else
    message.debug(self.parent.name, "targeting", "nothing")
    return false
  end
end

---what is the target relative to self? DefType are normally relative to the player
---@param target Entity
---@return string
function Decision:target_type(target)
  if self.parent.type == Def.DefType.enemy then
    if
      target.type == Def.DefType.friend
      or target.type == Def.DefType.player
      or target.type == Def.DefType.enemy -- enemies attack each other
    then
      return Def.DefType.enemy
      -- enemies have no friends
      -- elseif target.type == Def.DefType.enemy then
      --   return Def.DefType.friend
    end
  end
  return target.type
end

---@class Action
---@field name string
---@field weight number
---@field act fun(self: Decision): boolean

--- available actions
---@type table<string,Action>
Decision.actions = {
  attack_player = {
    name = "attack_player",
    weight = 50,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      -- attack player from 1 space away regardless of entity's available moves
      local can = self.parent ~= state.player
        and Move.manhattan_distance(
          self.parent.movement.row,
          self.parent.movement.col,
          state.player.movement.row,
          state.player.movement.col
        ) <= 1
        and self.parent.vision:can_see(state.player)
      if can then
        state.player:hit_by(self.parent)
        return true -- attack was attempted
      else
        return false
      end
    end,
  },

  wear = {
    name = "wear",
    weight = 10,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      return self.parent.inventory:fill_slots()
    end,
  },

  attack_enemies = {
    name = "attack_enemies",
    weight = 8,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local enemies, _ = state.scan_area(
        state.current_level,
        self.parent.movement.row,
        self.parent.movement.col,
        1 -- only right next to
      )
      for _, enemy in ipairs(enemies) do
        if enemy ~= self.parent and self.parent.vision:can_see(enemy) then
          self.parent.combat:attack(enemy.combat)
          return true -- attack was attempted
        end
      end
      return false
    end,
  },

  pickup_items = {
    name = "pickup_items",
    weight = 2,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local _, items = state.scan_area(
        state.current_level,
        self.parent.movement.row,
        self.parent.movement.col,
        1 -- only right next to
      )
      if #items > 0 then
        --TODO: they shouldn't pick everything up
        local item = items[1]
        local success = self.parent.inventory:npc_pickup_off_floor(item)
        if success then
          self.parent.movement:move_to(item.movement.row, item.movement.col)
        end
        return success
      end
      return false
    end,
  },

  cast_spell = {
    name = "cast_spell",
    weight = 4,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local spells = self.parent.inventory:get_spell_items()
      if #spells > 0 then
        -- random spell
        local spell = spells[math.random(#spells)]
        local enemies, items = state.scan_area(
          state.current_level,
          self.parent.movement.row,
          self.parent.movement.col,
          self.parent.vision:view_distance()
        )
        -- on close random enemy or item
        if #enemies > 0 then
          local enemy = enemies[math.random(#enemies)]
          return self.parent.speak:say(spell.speak.spell.inscription, enemy.name)
        elseif #items > 0 then
          local item = items[math.random(#items)]
          return self.parent.speak:say(spell.speak.spell.inscription, item.name)
        end
        return false
      end
      return false
    end,
  },

  choose_new_target = {
    name = "choose_new_target",
    weight = 3,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local targets = state.get_visible_entities(state.current_level, self.parent, self.parent.vision:view_distance())
      self:choose_target(targets)
      return true
    end,
  },

  move_towards_target = {
    name = "move_towards_target",
    weight = 30,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      return self.parent.movement:move_closer_to_target()
    end,
  },

  sneak_on = {
    name = "sneak_on",
    weight = 18,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      return self.parent.sneak:sneak_on()
    end,
  },

  sneak_off = {
    name = "sneak_off",
    weight = 12,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      return self.parent.sneak:sneak_off()
    end,
  },

  kick = {
    name = "kick",
    weight = 10,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local dir = utils.random_key(Move.directions)
      return self.parent.movement:kick(dir)
    end,
  },

  pick = {
    name = "pick",
    weight = 8,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      if self.parent.sneak.sneaking then
        local enemies, _ = state.scan_area(
          state.current_level,
          self.parent.movement.row,
          self.parent.movement.col,
          1 -- only right next to
        )
        for _, enemy in ipairs(enemies) do
          if enemy ~= self.parent and self.parent.vision:can_see(enemy) then
            return self.parent.sneak:pick_entity(enemy)
          end
        end
        return false
      else
        -- don't bother picking if not sneaking
        return false
      end
    end,
  },

  rename = {
    name = "rename",
    weight = 6,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      -- write your name on an item
      if #self.parent.inventory.items > 0 then
        local item_index = math.random(#self.parent.inventory.items)
        local item = self.parent.inventory.items[item_index]
        if item_index and item then
          if not utils.starts_with(item.name, item.name) then
            return self.parent.inventory:rename(tostring(item_index), self.parent.name .. "s_" .. item.name)
          end
        end
      end
      return false
    end,
  },

  drop = {
    name = "drop",
    weight = 4,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      if #self.parent.inventory.items > 0 then
        local item_index = math.random(#self.parent.inventory.items)
        if item_index then
          return self.parent.inventory:drop(tostring(item_index))
        end
      end
      return false
    end,
  },

  -- these actions cause there to be fewer total items
  --TODO: fuse?
  --TODO eat?

  rest = {
    name = "rest",
    weight = 1,
    ---@param self Decision
    ---@return boolean
    act = function(self)
      message.notify(self.parent.name, "is bored")
      return true
    end,
  },
}

function Decision:ensure_has_target()
  if not self.parent.attributes.target then
    local targets = state.get_visible_entities(state.current_level, self.parent, self.parent.vision:view_distance())
    self:choose_target(targets)
  end
end

---chose the action to perform and do it
function Decision:choose_action()
  self:ensure_has_target()

  local list = {}
  for _, action in pairs(Decision.actions) do
    table.insert(list, action)
  end
  for i = 1, #list + 1, 1 do
    local action, index = utils.weighted_random(list)
    if action and action ~= Decision.actions.rest then
      table.remove(list, index) -- don't try this again
      if action.act(self) then
        message.debug(self.parent.name, "chose", action.name)
        return
      else
        -- that action isn't possible this turn
        -- message.notify(self.parent.name, "failed at", action.name)
      end
    else
      -- message.notify(self.parent.name, "cannot chose")
    end
  end

  Decision.actions.rest.act(self)
  message.debug(self.parent.name, "fallback to rest")
end

return Decision
