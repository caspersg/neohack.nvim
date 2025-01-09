--- ability to speak
---

local state = require("neohack.state")
local message = require("neohack.message")
local Def = require("neohack.def")

---@class Speak
---@field parent Entity
---@field spell Spell
local Speak = {}
Speak.__index = Speak
Speak.__name = "Speak"

---comment
---@param parent Entity
---@return Speak
function Speak.new(parent, spell)
  local instance = {
    parent = parent,

    spell = spell,
  }
  setmetatable(instance, Speak)
  return instance
end

function Speak:inspect()
  return "inscription=" .. (self.spell and self.spell.inscription or "")
end
function Speak:attributes()
  return {
    --TODO: is there a way to treat this like attributes?
    -- inscription = self.spell and self.spell.inscription,
    -- effect = self.spell and self.spell.effect,
  }
end

---comment
---@param word string
---@return Entity[] spells
---@return string effects
function Speak:spells_spoken(word)
  ---@type Entity[]
  local casting = {}
  local effects = ""
  for _, spell_item in pairs(self.parent.inventory:get_spell_items()) do
    if word == spell_item.speak.spell.inscription then
      if spell_item.speak.spell.effect then
        table.insert(casting, spell_item)
        effects = effects .. spell_item.speak.spell.effect.name .. " "
      end
    end
  end
  return casting, effects
end

---comment
---@param target string
---@return Entity[] entities that heard the word
function Speak:entities_that_heard(target)
  local enemies, items = state.scan_area(
    state.current_bufnr,
    self.parent.movement.row,
    self.parent.movement.col,
    self.parent.vision:view_distance()
  )

  local seen = {}
  for _, enemy in ipairs(enemies) do
    table.insert(seen, enemy)
  end
  for _, item in ipairs(items) do
    table.insert(seen, item)
  end

  local heard = {}
  for _, entity in ipairs(seen) do
    -- local cast = (#casting > 0 and " cast " .. spell_names) or ""
    if target == entity.name then
      table.insert(heard, entity)
    end
  end
  return heard
end

---comment
---@param word string
---@param target string
---@return boolean always true, as speaking can't fail
function Speak:say(word, target)
  local casting, effects = self:spells_spoken(word)

  local entities = self:entities_that_heard(target)

  -- TODO: hearing their name could do other things not just spells
  for _, entity in ipairs(entities) do
    for _, spell in ipairs(casting) do
      if spell.speak.spell.effect then
        spell.speak.spell.effect.cast(entity, 1)
      end
    end
  end

  if target == "self" and #casting > 0 then
    for _, spell in ipairs(casting) do
      if spell.speak.spell.effect then
        spell.speak.spell.effect.cast(self.parent, 1)
      end
    end
    message.notify(self.parent.name, "cast", effects, "on themself")
  elseif #entities > 0 and #casting > 0 then
    message.notify(self.parent.name, "cast", effects, "on", #entities, target .. "s")
  elseif #entities > 0 then
    message.notify(self.parent.name, "said", word, "and was heard by", #entities, target .. "s")
  elseif #casting > 0 then
    message.notify(self.parent.name, "cast", effects, "on nothing")
  elseif target == nil then
    message.notify(self.parent.name, "said", word, "to themselves")
  else
    message.notify(self.parent.name, "said", word, "but no", target, "heard")
  end
  return true
end

return Speak
