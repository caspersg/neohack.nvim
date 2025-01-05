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
  return "randomness=" .. self.parent.attributes.randomness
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
        return old_target
      end
    end
  end

  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.player and entity ~= self.parent then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.friend and entity ~= self.parent then
      return entity
    end
  end
  for _, entity in ipairs(visible_targets) do
    if entity.type == Def.DefType.item and entity ~= self.parent then
      return entity
    end
  end
  return nil
end

function Decision:choose_target(visible_targets)
  local targets = ""
  for _, entity in ipairs(visible_targets) do
    targets = targets .. entity.name .. " "
  end
  -- message.notify(self.parent.name, "available targets", targets)

  local target = self:find_target(visible_targets)
  self.parent.attributes.target = target
  -- message.notify(self.parent.name, "targeting", (target and target.name or "nothing"))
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

--- available actions
Decision.actions = {
  attack_player = {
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
          )
          <= 1
      if can then
        state.player:hit_by(self.parent)
        return true -- attack was attempted
      else
        return false
      end
    end,
  },

  wear = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      return self.parent.inventory:fill_slots()
    end,
  },

  attack_enemies = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local enemies, _ = state.scan_area(
        state.current_bufnr,
        self.parent.movement.row,
        self.parent.movement.col,
        1 -- only right next to
      )
      if #enemies > 0 then
        for _, enemy in ipairs(enemies) do
          if enemy ~= self.parent then
            self.parent.combat:attack(enemy.combat)
            return true -- attack was attempted
          end
        end
      end
      return false
    end,
  },

  pickup_items = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local _, items = state.scan_area(
        state.current_bufnr,
        self.parent.movement.row,
        self.parent.movement.col,
        1 -- only right next to
      )
      if #items > 0 then
        --TODO: they shouldn't pick everything up
        local item = items[1]
        return self.parent.inventory:npc_pickup_off_floor(item)
      end
      return false
    end,
  },

  cast_spell = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local spells = self.parent.inventory:get_spell_items()
      if #spells > 0 then
        -- random spell
        local spell = spells[math.random(#spells)]
        local enemies, items = state.scan_area(
          state.current_bufnr,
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

  move_towards_target = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local targets = state.get_visible_entities(state.current_bufnr, self.parent, self.parent.vision:view_distance())
      self:choose_target(targets)
      return self.parent.movement:move_closer_to_target()
    end,
  },

  kick = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      local dir = utils.random_key(Move.directions)
      return self.parent.movement:kick(dir)
    end,
  },

  rename = {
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

  -- this actions cause there to be fewer total items
  --TODO: fuse?
  --TODO eat?

  wait = {
    ---@param self Decision
    ---@return boolean
    act = function(self)
      message.notify(self.parent.name, "is bored")
      return true
    end,
  },
}

function Decision:choose_action()
  local decisions = {
    "attack_player",
    "attack_enemies",
    "wear",
    "pickup_items",
    "rename",
    "drop",
    "cast_spell",
    "move_towards_target",
    "kick",
    "wait",
  }
  for _, name in ipairs(decisions) do
    local decision = Decision.actions[name]
    if decision.act(self) then
      -- message.notify(self.parent.name, "chose", name)
      return
    end
  end
end

return Decision
