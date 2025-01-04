local M = {}

local message = require("neohack.message")
local chance = require("neohack.chance")

---Fuses attributes from two into one with some chance
---@param one Entity
---@param two Entity
---@param skill number
---@param low_chance number
---@param high_chance number
---@return Entity | nil
function M.fuse_entities(one, two, skill, low_chance, high_chance)
  local n = one
  n.movement.block_vision = one.movement.block_vision or two.movement.block_vision
  n.movement.char = M.average_chars(one.movement.char, two.movement.char) or one.movement.char
  n.name = M.combine_strings_exclusive_alternating(one.name, two.name)
  n.movement.moves = M.combine_arrays_exclusive_alternating(one.movement.moves, two.movement.moves)

  local met = chance.action_success_bucket(skill, 0.1, 0, { 0, low_chance, high_chance })
  if met == nil then
    message.notify("Fuse failed for " .. two.name)
    return nil
  end

  local function select_attribute(func)
    return func(one.health.health, two.health.health),
      func(one.combat.durability, two.combat.durability),
      func(one.combat.damage, two.combat.damage),
      func(one.combat.hit_rate, two.combat.hit_rate),
      func(one.decision.randomness, two.decision.randomness),
      func(one.vision.vision, two.vision.vision)
  end
  if met == 0 then
    message.notify("Fuse of low quality for " .. two.name)
    n.health.health, n.combat.durability, n.combat.damage, n.combat.hit_rate, n.decision.randomness, n.vision.vision =
      select_attribute(M.min)
  elseif met == low_chance then
    message.notify("Fuse of mid quality for " .. two.name)
    n.health.health, n.combat.durability, n.combat.damage, n.combat.hit_rate, n.decision.randomness, n.vision.vision =
      select_attribute(M.average_numbers)
  else
    message.notify("Fuse of high quality for " .. two.name)
    n.health.health, n.combat.durability, n.combat.damage, n.combat.hit_rate, n.decision.randomness, n.vision.vision =
      select_attribute(M.max)
  end

  return n
end

M.handle_nil = function(one, two)
  if one == nil and two == nil then
    return nil
  elseif one == nil then
    return two
  elseif two == nil then
    return one
  end
end

--- Combine two strings by picking an alternating character from each, exclusively
--- @param one string
--- @param two string
--- @return string
M.combine_strings_exclusive_alternating = function(one, two)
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
--- @return Move[] | nil
M.combine_arrays_exclusive_alternating = function(one, two)
  if one == nil or two == nil then
    return M.handle_nil(one, two)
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

--- min of two numbers, handling nil values
--- @param one number | nil
--- @param two number | nil
--- @return number | nil
M.min = function(one, two)
  if one == nil or two == nil then
    return M.handle_nil(one, two)
  end
  return math.min(one, two)
end

--- Average two numbers, handling nil values
--- @param one number | nil
--- @param two number | nil
--- @return number | nil
M.average_numbers = function(one, two)
  if one == nil or two == nil then
    return M.handle_nil(one, two)
  end
  return (one + two) / 2
end

--- max of two numbers, handling nil values
--- @param one number | nil
--- @param two number | nil
--- @return number | nil
M.max = function(one, two)
  if one == nil or two == nil then
    return M.handle_nil(one, two)
  end
  return math.max(one, two)
end

-- Function to average two characters
---comment
---@param one string|nil
---@param two string|nil
---@return string|nil
M.average_chars = function(one, two)
  if one == nil or two == nil then
    return M.handle_nil(one, two)
  end
  local ascii1 = string.byte(one)
  local ascii2 = string.byte(two)
  local average_ascii = math.floor((ascii1 + ascii2) / 2)
  local average_char = string.char(average_ascii)
  return average_char
end

return M
