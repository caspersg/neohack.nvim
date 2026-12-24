local constant_defs = require("neohack.constant_defs")
local M = {
  ---@type table<string, string[]>
  enemy_list = nil,
  ---@type table<string, string[]>
  item_list = nil,
}

local Def = require("neohack.def")
local Entity = require("neohack.entity")
local moves = require("neohack.moves")
local state = require("neohack.state")
local spells = require("neohack.spells")
local utils = require("neohack.utils")
local message = require("neohack.message")
local tick_timer = require("neohack.tick_timer")
local api = require("neohack.api")

M.init = function()
  local root = api.io.path
  M.enemy_list = M.read_dictionary(root() .. "data/enemies.txt")
  M.item_list = M.read_dictionary(root() .. "data/items.txt")
end

M.read_dictionary = function(file_path)
  local words = {}
  -- Read the file and categorize words by their starting letter
  if not utils.file_exists(file_path) then
    error("file not found: " .. file_path)
    for i = 1, #constant_defs.letters do
      local letter = constant_defs.letters:sub(i, i)
      words[letter] = letter
    end
    return words
  end
  for line in io.lines(file_path) do
    local first_letter = line:sub(1, 1):lower()
    if not words[first_letter] then
      words[first_letter] = {}
    end
    table.insert(words[first_letter], line)
  end
  return words
end

M.random_word_starting_with = function(words, letter)
  letter = letter:lower()
  local matching_words = words[letter]
  if matching_words and #matching_words > 0 then
    return matching_words[math.random(1, #matching_words)]
  else
    error("none found for " .. letter)
  end
end

M.random_letter = function()
  local index = math.random(1, #constant_defs.letters_lower)
  return constant_defs.letters_lower:sub(index, index)
end

-- Helper function to allocate portions of total points to each stat
M.allocate_portions = function(total_points)
  local portions = {}

  local health = math.random()
  local damage = math.random()
  local durability = math.random()
  local hit_rate = math.random()
  local randomness = math.random()
  local vision = math.random()
  local speed = math.random()

  local total = health + damage + durability + hit_rate + randomness + vision + speed

  portions.health = (health / total) * total_points
  portions.damage = (damage / total) * total_points
  portions.durability = (durability / total) * total_points
  portions.hit_rate = (hit_rate / total) * total_points
  portions.randomness = (randomness / total) * total_points
  portions.vision = (vision / total) * total_points
  portions.speed = (speed / total) * total_points

  return portions
end

local function calculate_stat_integer(base, level, multiplier)
  return math.floor(0.5 + math.max(1, math.min(10, base + (level * multiplier))))
end

local function calculate_stat_float(base, level, multiplier)
  return math.max(0.01, math.min(1.0, base + (level * multiplier)))
end

local function calculate_stat_float_max10(base, level, multiplier)
  return math.max(0.1, math.min(10.0, base + (level * multiplier)))
end

M.generate_item = function()
  local char = M.random_letter()
  local name = M.random_word_starting_with(M.item_list, char)
  local total_points = state.current_level * math.random() * 10
  -- local total_points = 10 * math.random() * 10
  local portions = M.allocate_portions(total_points)

  local health = calculate_stat_integer(1, portions.health, 2)
  local durability = calculate_stat_integer(0, portions.durability, 5)
  local damage = calculate_stat_integer(1, portions.damage, 1.5)
  local hit_rate = calculate_stat_float(0.1, portions.hit_rate, 0.05)
  local randomness = calculate_stat_float(0.2, portions.randomness, 0.5)
  local vision = calculate_stat_float(0.2, portions.vision, 0.1)
  local speed = calculate_stat_float_max10(0.1, portions.speed, 10)
  local block_vision = math.random() > 0.9
  local view_distance = math.random(2, 10)
  local spell = nil

  local new_def = Def.new({
    type = Def.DefType.item,
    char = char,
    name = name,
    health = health,
    damage = damage,
    durability = durability,
    hit_rate = hit_rate,
    randomness = randomness,
    block_vision = block_vision,
    vision = vision,
    speed = speed,
    spell = spell,
    -- TODO: random moveset
    moves = moves.eight,
    view_distance = view_distance,
  })

  -- print(
  --   "item ",
  --   new_def.char,
  --   "total",
  --   total_points,
  --   "h",
  --   new_def.health,
  --   "dur",
  --   new_def.durability,
  --   "dam",
  --   new_def.damage,
  --   "hit",
  --   new_def.hit_rate,
  --   "ran",
  --   new_def.randomness,
  --   "vis",
  --   new_def.vision
  -- )
  return new_def
end

M.generate_enemy = function()
  local char = M.random_letter()
  local name = M.random_word_starting_with(M.enemy_list, char)
  local total_points = state.current_level * math.random() * 2
  -- local total_points = 10 * math.random() * 2
  local portions = M.allocate_portions(total_points)

  local health = calculate_stat_integer(1, portions.health, 2)
  local durability = calculate_stat_integer(1, portions.durability, 2)
  local damage = calculate_stat_integer(0.1, portions.damage, 1.5)
  local hit_rate = calculate_stat_float(0.1, portions.hit_rate, 0.05)
  local randomness = calculate_stat_float(0.2, portions.randomness, 0.5)
  local vision = calculate_stat_float(0.2, portions.vision, 0.1)
  local speed = calculate_stat_float_max10(0.1, portions.speed, 10)
  local view_distance = math.random(3, 15)
  local block_vision = math.random() > 0.5

  local new_def = Def.new({
    type = Def.DefType.enemy,
    char = string.upper(char),
    name = name,
    health = health,
    damage = damage,
    durability = durability,
    hit_rate = hit_rate,
    randomness = randomness,
    block_vision = block_vision,
    vision = vision,
    speed = speed,
    view_distance = view_distance,
    -- TODO: random moveset
    moves = moves.eight,
  })

  -- print(
  --   "enemy ",
  --   new_def.char,
  --   "total",
  --   total_points,
  --   "h",
  --   new_def.health,
  --   "dur",
  --   new_def.durability,
  --   "dam",
  --   new_def.damage,
  --   "hit",
  --   new_def.hit_rate,
  --   "ran",
  --   new_def.randomness,
  --   "vis",
  --   new_def.vision
  -- )
  return new_def
end

-- TODO: finish or delete
local function generate_spell()
  return function(entity)
    -- Get all the fields of the entity
    local fields = {}
    for k in pairs(entity) do
      table.insert(fields, k)
    end

    -- Randomly select one field
    local random_field = fields[math.random(#fields)]

    -- Make a change to the selected field
    local change_value = math.random(1, 10) -- Example change value
    entity[random_field] = (entity[random_field] or 0) + change_value

    print("Field '" .. random_field .. "' changed by " .. change_value .. ". New value: " .. entity[random_field])
  end
end

---comment
---@return Entity
M.example_entity = function()
  return Entity.new(M.generate_enemy(), 0, 0)
end

---comment
---@return table
M.numeric_attributes = function()
  local attrs = {}
  for key, value in utils.sorted_pairs(M.example_entity():get_attributes()) do
    -- includes both float and integer
    if type(value) == "number" then
      attrs[key] = value
    end
  end
  return attrs
end

---comment
---@return Effect
M.generate_effect = function()
  -- use an example enemy definition
  local attribute = utils.random_key(M.numeric_attributes())
  local plus = math.random(0, 1)
  local name = ""
  if plus == 0 then
    name = attribute .. "_plus"
  else
    name = attribute .. "_minus"
  end
  local time = math.random(5, 20)

  local spell = {
    name = name,
    cast = function(target, amount)
      local old = target[attribute]
      local change_value = 1 * amount
      if target.attributes[attribute] ~= nil then
        if plus == 0 then
          target.attributes[attribute] = target.attributes[attribute] + change_value
        else
          target.attributes[attribute] = target.attributes[attribute] - change_value
        end
      end
      tick_timer.add_event(time, function(tick)
        if tick <= 0 then
          target[attribute] = old
          message.notify(name .. " wore off on " .. target.name)
          return true
        end
      end)
    end,
  }

  return spell
end

---comment
---@return Spell
M.generate_spell = function()
  local inscription = M.random_word_starting_with(M.item_list, M.random_letter())
  local random_key = utils.random_key(spells.effects)
  local effect = nil
  if math.random(0, 1) == 0 then
    effect = spells.effects[random_key]
  else
    effect = M.generate_effect()
  end
  -- print("generate spell", inscription, vim.inspect(effect))
  return {
    inscription = inscription,
    effect = effect,
  }
end

return M
