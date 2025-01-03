local defs = require("neohack.defs")
local state = require("neohack.state")

local M = {}

--TODO: is this actually used now that maps are generated? it creates entities from the existing chars
--- Read buffer content and update the cells for a specific buffer
---@param bufnr integer
---@return Entity[][]
M.read_a_buf = function(bufnr)
  local new_cells = {} -- prepare a new frame
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  for row, value in ipairs(lines) do
    local result = {}
    for col = 1, #value do
      local char = value:sub(col, col)
      result[col] = state.entity_generator.new_entity_from_char(char, row, col)
    end
    new_cells[row] = result
  end
  return new_cells
end

return M
