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

function Speak:say(words)
  local word_str = table.concat(words, " ")
  message.notify(self.parent.name, "said", word_str)

  local spell_names = ""
  ---@type Entity[]
  local casting = {}
  for _, spell_item in pairs(self.parent.inventory:get_spell_items()) do
    if string.find(word_str, spell_item.speak.spell.inscription) ~= nil then
      if spell_item.speak.spell.effect then
        table.insert(casting, spell_item)
        spell_names = spell_names .. spell_item.speak.spell.effect.name .. " "
      end
    end
  end
  if #casting > 0 then
    message.notify(self.parent.name, "casting", spell_names)
  end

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

  for _, entity in ipairs(seen) do
    local cast = (#casting > 0 and " cast " .. spell_names) or ""
    if string.find(word_str, entity.name) ~= nil then
      if entity.type == Def.DefType.enemy then
        message.notify(entity.name, "heard", self.parent.name, cast)
      end
      for _, spell in ipairs(casting) do
        if spell.speak.spell.effect then
          spell.speak.spell.effect.cast(entity, 1)
          message.notify(self.parent.name, "Cast", spell.speak.spell.effect.name, "on", entity.name)
        end
      end
    end
  end
end

return Speak
