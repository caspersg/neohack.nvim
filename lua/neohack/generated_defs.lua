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

M.generate_item = function()
  local char = M.random_letter()
  -- print("gen item " .. char)
  local name = M.random_word_starting_with(M.enemy_list, char)

  local new_def = Def.new({
    type = Def.DefType.item,
    char = char,
    name = name,
    damage = math.random(10),
    durability = math.random(100),
    hit_rate = math.random(),
    health = math.random(10),
    -- TODO: random moveset
    randomness = math.random(),
    block_vision = math.random() > 0.5,
    vision = math.random(),
  })
  -- print("generated item " .. new_def.char .. " " .. new_def.name)
  return new_def
end

M.generate_enemy = function()
  local char = M.random_letter()
  -- print("gen enemy " .. char)
  local name = M.random_word_starting_with(M.enemy_list, char)
  -- TODO: tweak enemies based on level better
  local new_def = Def.new({
    type = Def.DefType.enemy,
    char = char,
    name = name,
    health = (math.random(10) * state.current_level) / 3,
    -- TODO: random moveset
    moves = moves.eight,
    randomness = math.random(),
    damage = math.random(1) * state.current_level,
    hit_rate = (math.random() * state.current_level) / 5,
    block_vision = math.random() > 0.5,
    vision = math.random(),
  })
  -- print("generated enemy " .. new_def.char .. " " .. new_def.name)
  return new_def
end

return M
