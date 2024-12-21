local M = {
  enemy_list = nil,
  item_list = nil,
}

local Def = require("neohack.def")
local moves = require("neohack.moves")
local state = require("neohack.state")

M.init = function()
  M.enemy_list = M.read_dictionary("data/enemies.txt")
  M.item_list = M.read_dictionary("data/items.txt")
end

M.read_dictionary = function(file_path)
  local words = {}
  -- Read the file and categorize words by their starting letter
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
    return nil
  end
end

M.random_letter = function()
  local letters = "abcdefghijklmnopqrstuvwxyz"
  local index = math.random(1, #letters)
  return letters:sub(index, index)
end

local function calculate_stat_integer(base, level, multiplier)
  return math.max(1, math.min(10, base + (level * multiplier)))
end

local function calculate_stat_float(base, level, multiplier)
  return math.max(0.01, math.min(1.0, base + (level * multiplier)))
end

M.generate_item = function()
  local char = M.random_letter()
  -- print("gen item " .. char)
  local name = M.random_word_starting_with(M.item_list, char)

  local level = state.current_level * math.random()

  local health = calculate_stat_integer(1, level, 2)
  local damage = calculate_stat_integer(1, level, 1.5)
  local hit_rate = calculate_stat_float(0.1, level, 0.05)
  local vision = calculate_stat_float(0.2, level, 0.1)
  local block_vision = math.random() > 0.5

  local new_def = Def.new({
    type = Def.DefType.item,
    char = char,
    name = name,
    health = health,
    damage = damage,
    durability = math.random(100),
    hit_rate = hit_rate,
    randomness = math.random(),
    block_vision = block_vision,
    vision = vision,
    -- moves = moves.eight,
  })
  -- print("generated item " .. new_def.char .. " " .. new_def.name)
  return new_def
end

M.generate_enemy = function()
  local char = M.random_letter()
  local name = M.random_word_starting_with(M.enemy_list, char)

  local level = state.current_level * math.random()

  local health = calculate_stat_integer(1, level, 2)
  local damage = calculate_stat_integer(1, level, 1.5)
  local hit_rate = calculate_stat_float(0.1, level, 0.05)
  local vision = calculate_stat_float(0.2, level, 0.1)
  local block_vision = math.random() > 0.5

  local new_def = Def.new({
    type = Def.DefType.enemy,
    char = char,
    name = name,
    health = health,
    damage = damage,
    durability = math.random(100),
    hit_rate = hit_rate,
    randomness = math.random(),
    block_vision = block_vision,
    vision = vision,
    -- TODO: random moveset
    moves = moves.eight,
  })

  return new_def
end

return M
