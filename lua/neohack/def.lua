--- @class Def
--- @field type string
--- @field block_vision boolean
--- @field char string
--- @field name string
--- @field health nil | number
--- @field durability nil | number
--- @field damage nil | number
--- @field hit_rate nil | number -- how accurate entity is as a weapon
--- @field moves nil | Move[] -- the moves this entity can make
--- @field randomness nil | number -- how chaotic entity is
--- @field vision nil | number -- how well entity can see movements and attacks
local Def = {}
Def.__index = Def

function Def.new(args)
  local instance = setmetatable({}, Def)
  instance.type = args.type
  instance.block_vision = args.block_vision
  instance.char = args.char

  instance.name = args.name
  instance.health = args.health
  instance.durability = args.durability
  instance.damage = args.damage
  instance.hit_rate = args.hit_rate

  instance.moves = args.moves
  instance.randomness = args.randomness
  instance.vision = args.vision
  -- TODO: add per entity highlight
  return instance
end

--- Combine two strings by picking an alternating character from each, exclusively
--- @param one string | nil
--- @param two string | nil
--- @return string | nil
local function combine_strings_exclusive_alternating(one, two)
  if one == nil and two == nil then
    return nil
  elseif one == nil then
    return two
  elseif two == nil then
    return one
  end
  local combined = {}
  local len1, len2 = #one, #two
  local max_len = math.max(len1, len2)

  for i = 1, max_len do
    if i % 2 == 1 then
      if i <= len1 then
        table.insert(combined, one:sub(i, i))
      end
    else
      if i <= len2 then
        table.insert(combined, two:sub(i, i))
      end
    end
  end

  return table.concat(combined)
end

--- Combine two arrays by picking an alternating element from each, exclusively
--- @param one table | nil
--- @param two table | nil
--- @return table | nil
local function combine_arrays_exclusive_alternating(one, two)
  if one == nil and two == nil then
    return nil
  elseif one == nil then
    return two
  elseif two == nil then
    return one
  end
  local combined = {}
  local len1, len2 = #one, #two
  local max_len = math.max(len1, len2)

  for i = 1, max_len do
    if i % 2 == 1 then
      if i <= len1 then
        table.insert(combined, one[i])
      end
    else
      if i <= len2 then
        table.insert(combined, two[i])
      end
    end
  end

  return combined
end

--- Average two numbers, handling nil values
--- @param one number | nil
--- @param two number | nil
--- @return number | nil
local function average_numbers(one, two)
  if one == nil and two == nil then
    return nil
  elseif one == nil then
    return two
  elseif two == nil then
    return one
  else
    return (one + two) / 2
  end
end

function Def.merge(one, two)
  local n = setmetatable({}, Def)
  n.type = one.type
  n.block_vision = one.block_vision or two.block_vision
  n.char = one.char or two.char
  n.name = combine_strings_exclusive_alternating(one.name, two.name)
  n.moves = combine_arrays_exclusive_alternating(one.moves, two.moves)

  -- average values
  n.health = average_numbers(one.health, two.health)
  n.durability = average_numbers(one.durability, two.durability)
  n.damage = average_numbers(one.damage, two.damage)
  n.hit_rate = average_numbers(one.hit_rate, two.hit_rate)
  n.randomness = average_numbers(one.randomness, two.randomness)
  n.vision = average_numbers(one.vision, two.vision)

  return n
end

return Def
