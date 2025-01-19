local Def = require("neohack.def")
local tick_timer = require("neohack.tick_timer")
local message = require("neohack.message")
local moves = require("neohack.moves")
local utils = require("neohack.utils")

local M = {}

---@class Effect
---@field name string name of the effect
---@field cast function(target: Def, amount: number)

---@class Spell
---@field inscription string the words to cast the spell
---@field effect Effect the effect of the spell

---@type table<string, table>
M.effects = {

  friendship = {
    name = "friendship",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.type == Def.DefType.enemy then
        target.type = Def.DefType.friend
        target.attributes.block_vision = false
        tick_timer.add_event(4, function(tick)
          if tick <= 0 then
            target.type = Def.DefType.enemy
            target.attributes.block_vision = false
            message.notify("friendship wore off on " .. target.name)
            return true
          end
        end)
      end
    end,
  },

  sentience = {
    name = "sentience",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      -- TODO: bring items to life
      -- TODO: randomly enemy or friend
      if target.type == Def.DefType.item then
        if amount > 0.5 then
          target.type = Def.DefType.friend
          target.attributes.block_vision = false
        else
          target.type = Def.DefType.enemy
        end
        tick_timer.add_event(10, function(tick)
          if tick <= 0 then
            target.type = Def.DefType.item
            message.notify("sentience wore off on " .. target.name)
            return true
          end
        end)
      end
    end,
  },

  peering = {
    name = "peering",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      target.attributes.block_vision = false
    end,
  },

  --TODO: stop sneaking?
  --TODO: pickpocket

  -- TODO: change char spell?

  -- TODO: change name spell?

  hurt = {
    name = "hurt",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.health then
        target.attributes.health = target.attributes.health - (1 * amount)
        -- death with be checked on next tick
      end
    end,
  },

  erosion = {
    name = "erosion",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.durability then
        target.attributes.durability = target.attributes.durability - (1 * amount)
      end
    end,
  },

  blunting = {
    name = "blunting",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.damage then
        local old = target.attributes.damage
        target.attributes.damage = target.attributes.damage - (1 * amount)
        tick_timer.add_event(10, function(tick)
          if tick <= 0 then
            target.attributes.damage = old
            message.notify("sharpen wore off on " .. target.name)
            return true
          end
        end)
      end
    end,
  },
  sharpen = {
    name = "sharpen",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.damage then
        local old = target.attributes.damage
        target.attributes.damage = target.attributes.damage + (1 * amount)
        tick_timer.add_event(10, function(tick)
          if tick <= 0 then
            target.attributes.damage = old
            message.notify("sharpen wore off on " .. target.name)
            return true
          end
        end)
      end
    end,
  },

  disruption = {
    name = "disruption",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.hit_rate then
        target.attributes.hit_rate = target.attributes.hit_rate - (1 * amount)
      end
    end,
  },

  still = {
    name = "still",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      local old_moves = target.movement.moves
      target.movement.moves = moves.still
      tick_timer.add_event(10, function(tick)
        if tick <= 0 then
          target.movement.moves = old_moves
          message.notify("still wore off on " .. target.name)
          return true
        end
      end)
    end,
  },

  confuse = {
    name = "confuse",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      local old_moves = target.movement.moves
      local random_move_key = utils.random_key(moves)
      target.movement.moves = moves[random_move_key]
      tick_timer.add_event(10, function(tick)
        if tick <= 0 then
          target.movement.moves = old_moves
          message.notify("confuse wore off on " .. target.name)
          return true
        end
      end)
    end,
  },

  chaos = {
    name = "chaos",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.randomness then
        target.attributes.randomness = target.attributes.randomness + (0.5 * amount)
      end
    end,
  },

  blind = {
    name = "blind",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      if target.attributes.vision then
        target.attributes.vision = target.attributes.vision - (0.5 * amount)
      end
    end,
  },

  fear = {
    name = "fear",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      target.attributes.scared = 0.2 * amount
    end,
  },

  wizard_eyes = {
    name = "wizard eyes",
    ---comment
    ---@param target Entity
    ---@param amount number
    cast = function(target, amount)
      -- TODO: should be used for identifying magic or hidden
      -- if item and has spell, then rename to effect
      target.attributes.block_vision = false
      target.movement.seen = true
    end,
  },
}

return M
