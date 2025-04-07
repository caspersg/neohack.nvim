local M = {
  ---@type Display
  f = nil,
  viewX = 0,
}
local ROT = require("lib.rotLove.rot")
local constant_defs = require("neohack.constant_defs")

M.init = function(viewY, viewX, messageX)
  M.f = ROT.Display(viewY, viewX + messageX)
  M.viewX = viewX
end

M.write_buf = function(cells)
  -- local lines = {}
  for row_index, row in ipairs(cells) do
    -- local value = {}
    for col_index, entity in ipairs(row) do
      if entity.movement.visible then
        -- if not state.player.vision:can_see(entity) then
        --   if state.debug then
        --     table.insert(value, "^")
        --   else
        --     table.insert(value, " ")
        --   end
        -- else
        -- table.insert(value, entity.movement.char)
        M.f:write(entity.movement.char, row_index, col_index)
        -- end
      elseif entity.movement.seen then
        -- table.insert(value, entity.movement.char)
        M.f:write(entity.movement.char, row_index, col_index)
      else
        -- table.insert(value, constant_defs.not_visible)
        M.f:write(constant_defs.not_visible, row_index, col_index)
      end
    end
    -- lines[row_index] = table.concat(value)
  end
  -- vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
end

M.notify = function(...)
  local msg = table.concat(..., " ")
  -- print({ ... })
  -- TODO: make a message view
  M.f:write(string.sub(msg, 1, 100), 1, M.viewX)
end

return M
