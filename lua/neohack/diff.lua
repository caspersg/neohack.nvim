local M = {}

local buffer = require("neohack.buffer")

M.detect_changes = function()
  local buffer_lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local buffer_str = table.concat(buffer_lines, "\n")

  local char_array = buffer.lines
  local new_lines = {}
  for _, line in ipairs(char_array) do
    table.insert(new_lines, table.concat(line))
  end
  local frame = table.concat(new_lines, "\n")

  -- print("diff frame:" .. frame .. " new:" .. buffer_str)
  local changes = M.get_diff_changes(frame, buffer_str)

  local lines1 = { "Hello world", "hi" }
  local lines2 = { "Hello there", "hi" }

  local diffs = vim.diff(lines1, lines2, { result_type = "indices" })

  print("hello " .. vim.inspect(diffs))

  -- for _, change in ipairs(changes) do
  --   if change.type == "insert" then
  --     print(string.format("Insert at row: %d, col: %d, text: '%s'", change.row, change.col, change.text))
  --   elseif change.type == "delete" then
  --     print(string.format("Delete at row: %d, col: %d, text: '%s'", change.row, change.col, change.text))
  --   elseif change.type == "replace" then
  --     print(
  --       string.format(
  --         "Replace at row: %d, col: %d, old_text: '%s', new_text: '%s'",
  --         change.row,
  --         change.col,
  --         change.old_text,
  --         change.new_text
  --       )
  --     )
  --   end
  -- end
end

M.get_diff_changes = function(old, new)
  local diffs = vim.diff(old, new, { result_type = "indices" })

  if diffs == nil then
    print("No diff")
    return {}
  end

  if type(diffs) == "string" then
    print("Error in diff: " .. diffs)
    return {}
  end

  local changes = {}
  print("diffs " .. vim.inspect(diffs) .. "\nold:" .. old .. "\nnew:" .. new)
  for _, diff in ipairs(diffs) do
    local start1, count1, start2, count2 = unpack(diff)
    if count1 > 0 then
      table.insert(changes, { type = "del", row = 1, col = start1, text = old:sub(start1, count1) })
    end
    if count2 > 0 then
      table.insert(changes, { type = "ins", row = 1, col = start2, text = new:sub(start2, count2) })
    end
  end

  print("changes " .. vim.inspect(changes))
  return changes
end

M.compare_2D_char_arrays = function(array1, array2)
  local changes = {}

  local max_rows = math.max(#array1, #array2)

  for row = 1, max_rows do
    local line1 = array1[row] or {}
    local line2 = array2[row] or {}

    local max_cols = math.max(#line1, #line2)

    for col = 1, max_cols do
      local char1 = line1[col] or ""
      local char2 = line2[col] or ""

      if char1 ~= char2 then
        if char1 == "" then
          table.insert(changes, { type = "insert", row = row, col = col, char = char2 })
        elseif char2 == "" then
          table.insert(changes, { type = "delete", row = row, col = col, char = char1 })
        else
          table.insert(changes, { type = "replace", row = row, col = col, old_char = char1, new_char = char2 })
        end
      end
    end
  end

  return changes
end

-- Example usage
local array1 = {
  { "H", "e", "l", "l", "o" },
  { "W", "o", "r", "l", "d" },
}

local array2 = {
  { "H", "a", "l", "l", "o" },
  { "W", "o", "r", "d" },
  { "!" },
}

local changes = compare_2D_char_arrays(array1, array2)

for _, change in ipairs(changes) do
  if change.type == "insert" then
    print(string.format("Insert at row: %d, col: %d, char: '%s'", change.row, change.col, change.char))
  elseif change.type == "delete" then
    print(string.format("Delete at row: %d, col: %d, char: '%s'", change.row, change.col, change.char))
  elseif change.type == "replace" then
    print(
      string.format(
        "Replace at row: %d, col: %d, old_char: '%s', new_char: '%s'",
        change.row,
        change.col,
        change.old_char,
        change.new_char
      )
    )
  end
end

return M
