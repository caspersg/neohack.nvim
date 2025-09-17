local M = {}

M.table_deep_copy = function(orig)
  local orig_type = type(orig)
  local copy
  if orig_type == "table" then
    copy = {}
    for k, v in next, orig, nil do
      copy[M.table_deep_copy(k)] = M.table_deep_copy(v)
    end
    setmetatable(copy, M.table_deep_copy(getmetatable(orig)))
  else -- number, string, boolean, etc
    copy = orig
  end
  return copy
end

---
---@param ... any
---@return string
M.concatenate_strings = function(...)
  local result = ""
  for _, str in ipairs({ ... }) do
    -- TODO: slow?
    -- result = result .. M.to_string(str) .. " "
    result = result .. str .. " "
  end
  return result
end

--- convert anything to a string
---@param x any
---@return string
M.to_string = function(x)
  local result = ""
  if type(x) ~= "table" then
    return tostring(x)
  end
  if x[1] then
    -- probably an array
    result = result .. "{"
    for _, value in ipairs(x) do
      result = result .. M.to_string(value) .. ","
    end
    result = result .. "}"
    return result
  end

  -- else an object
  result = result .. "{"
  for key, value in pairs(x) do
    local formattedKey = tostring(key)
    result = result .. formattedKey .. "=" .. M.to_string(value) .. ","
  end
  result = result .. "}"

  return result
end

---comment
---@param map table
---@return any[] the keys in an array
M.keys = function(map)
  local keys = {}
  for k, _ in pairs(map) do
    table.insert(keys, k)
  end
  return keys
end

---comment
---@param array any[]
---@return any[]
M.reverse_array = function(array)
  local reversed = {}
  for i = #array, 1, -1 do
    table.insert(reversed, array[i])
  end
  return reversed
end

---comment
---@param str string|nil
---@return string[]|nil
M.split_words = function(str)
  if not str then
    return nil
  end
  local words = {}
  for word in string.gmatch(str, "%S+") do
    table.insert(words, word)
  end
  return words
end

---comment
---@param input string
---@return string[]
M.split_to_chars = function(input)
  local chars = {}
  for i = 1, #input do
    chars[i] = input:sub(i, i)
  end
  return chars
end

---comment
---@param strings string[]
---@return string[]
M.strings_to_ints = function(strings)
  local result = {}
  for _, word in ipairs(strings) do
    local i = M.string_to_int(word)
    if i then
      table.insert(result, i)
    end
  end
  return result
end

---comment
---@param str string
---@return integer?
M.string_to_int = function(str)
  local num = tonumber(str)
  if num then
    return math.floor(num)
  else
    return nil
  end
end

---comment
---@param strings string[]
---@return table<string,integer>
M.list_to_count_map = function(strings)
  local count_map = {}
  for _, str in ipairs(strings) do
    if count_map[str] then
      count_map[str] = count_map[str] + 1
    else
      count_map[str] = 1
    end
  end
  return count_map
end

---comment
---@param table table<any,any>
---@return any
M.random_key = function(table)
  local keys = M.keys(table)
  local random_key = keys[math.random(1, #keys)]
  return random_key
end

M.split_lines = function(chars)
  local patterns = {}
  for line in chars:gmatch("([^\n]*)\n?") do
    if #line > 0 then
      table.insert(patterns, line)
    end
  end
  return patterns
end

M.capitalize_first_letter = function(str)
  return str:gsub("^%l", string.upper)
end

---comment
---@param t table<any,any>
---@return function
M.sorted_pairs = function(t)
  local keys = {}
  for k in pairs(t) do
    table.insert(keys, k)
  end
  table.sort(keys)
  local i = 0
  return function()
    i = i + 1
    if keys[i] then
      return keys[i], t[keys[i]]
    end
  end
end

--TODO: mixin components
M.mixin = function(target, ...)
  local args = { ... }
  for _, source in ipairs(args) do
    for key, value in pairs(source) do
      if type(value) == "function" then
        target[key] = value
      end
    end
  end
  return setmetatable(target, {
    __index = function(t, k)
      for _, source in ipairs(args) do
        if source[k] then
          return source[k]
        end
      end
    end,
  })
end

---comment
---@param str string
---@param prefix string
---@return boolean
M.starts_with = function(str, prefix)
  return string.sub(str, 1, string.len(prefix)) == prefix
end

---comment
---@param str string
---@param suffix string
---@return boolean
M.ends_with = function(str, suffix)
  return str:sub(-#suffix) == suffix
end

-- Define the decisions and their weights
-- Function to select a decision based on weights
---comment
---@param actions EntityAction[]
---@return EntityAction?
---@return number?
M.weighted_random = function(actions)
  local totalWeight = 0
  for _, action in ipairs(actions) do
    totalWeight = totalWeight + action.weight
  end

  local randomWeight = math.random() * totalWeight
  local cumulativeWeight = 0

  for index, action in ipairs(actions) do
    cumulativeWeight = cumulativeWeight + action.weight
    if randomWeight <= cumulativeWeight then
      return action, index
    end
  end
  return nil, nil
end

M.sleep = function(a)
  local sec = tonumber(os.clock() + a)
  while os.clock() < sec do
  end
end

---comment
---@param array any
---@return table
M.unique = function(array)
  local seen = {}
  local unique_array = {}
  for _, item in ipairs(array) do
    if not seen[item] then
      table.insert(unique_array, item)
      seen[item] = true
    end
  end
  return unique_array
end

--- restrict to boundary
---@param value number
---@param min number
---@param max number
---@return number
M.bounded = function(value, min, max)
  return math.max(math.min(value, max), min)
end

---@param list any[]
---@param item any
M.contains = function(list, item)
  for _, v in ipairs(list) do
    if v == item then
      return true
    end
  end
  return false
end

M.file_exists = function(name)
  local f = io.open(name, "r")
  if f ~= nil then
    io.close(f)
    return true
  else
    return false
  end
end

return M
