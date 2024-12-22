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

M.reverse_array = function(array)
  local reversed = {}
  for i = #array, 1, -1 do
    table.insert(reversed, array[i])
  end
  return reversed
end

return M
