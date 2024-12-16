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

return M
