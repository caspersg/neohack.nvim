local view_buffer = require("neohack.vim.view_buffer")
local M = {
  ---@type table<number, integer> level to bufnr
  levels = {},
  ---@type table<integer, table<integer, string>> row to col to highlight group
  highlights = {},
}

local message = require("neohack.vim.vim_message")

--- Open the UI elements
M.open_ui = function()
  vim.cmd("silent! only")
  message.open()
  vim.fn.setreg('"', "")
end

local namespace = vim.api.nvim_create_namespace("NeoHack")

local function write_highlight(row, col, highlight)
  local bufnr = 0
  if highlight then
    vim.schedule(function()
      vim.api.nvim_buf_add_highlight(bufnr, namespace, highlight, row - 1, col - 1, col)
    end)
  end
end

--- write the full set of lines to the buffer
---@param lines string[]
M.write_buf = function(lines)
  local current_bufnr = 0
  vim.api.nvim_buf_set_lines(current_bufnr, 0, -1, false, lines)

  for row_index, row in ipairs(lines) do
    for col_index = 1, #row do
      local highlight_row = M.highlights[row_index]
      if highlight_row then
        local highlight = highlight_row[col_index]
        if highlight then
          write_highlight(row_index, col_index, highlight)
        end
      end
    end
  end
  M.highlights = {} -- clear color for next frame
end

--- Write a single character to the buffer at the specified position
---@param row integer
---@param col integer
---@param char string a single char
M.write_pos = function(row, col, char)
  vim.api.nvim_buf_set_text(0, row - 1, col - 1, row - 1, col, { char })
  local highlight_row = M.highlights[row]
  if highlight_row then
    write_highlight(row, col, highlight_row[col])
  end
end

---comment
---@param level integer
M.new_view = function(level)
  local new_bufnr = vim.api.nvim_create_buf(true, false)
  vim.api.nvim_set_current_buf(new_bufnr)
  M.levels[level] = new_bufnr
end

--- Set up the buffer with the given handlers
---@param handlers table|nil
M.setup_view = function(handlers)
  vim.api.nvim_set_current_buf(0)

  view_buffer._remove_handlers(0)
  if handlers ~= nil then
    view_buffer._add_handlers(0, handlers)
  end
  view_buffer._set_buffer_settings()
end

--- Unset the buffer and restore original settings
M.unsetup_view = function()
  view_buffer._remove_handlers(0)
  -- M._restore_original_settings(buffer)
end

M.rgb_to_hex = function(rgb)
  return string.format("#%02X%02X%02X", rgb.red, rgb.green, rgb.blue)
end

local function create_highlight(name, rgb, fgbg)
  -- Convert RGB to hex
  local color = M.rgb_to_hex(rgb)
  local highlight_group = name:gsub("[^%w]", "_") .. color:gsub("#", "_")
  -- message.debug("highlight_group", highlight_group, color)
  --TODO: do we really want totally unique highlight group for every entity?
  --TODO: memoize
  vim.api.nvim_command("highlight " .. highlight_group .. fgbg .. color)
  return highlight_group
end

--- Create a color
--- @param name string name to base the color on
--- @param rgb table
--- @return string highlight group for the color
M.create_color = function(name, rgb)
  return create_highlight(name, rgb, " guifg=")
end

--- Create a background color
--- @param name string name to base the color on
--- @param rgb table
--- @return string highlight group for the color
M.create_background_color = function(name, rgb)
  return create_highlight(name, rgb, " guibg=")
end

--- Set highlight for a specific position in a specific buffer
---@param row integer
---@param col integer
---@param highlight string? highlight group
M.set_highlight = function(row, col, highlight)
  local highlight_row = M.highlights[row]
  if not highlight_row then
    M.highlights[row] = {}
  end
  M.highlights[row][col] = highlight
end

-- --- Highlight hit at a specific position in a specific buffer
-- ---@param row integer
-- ---@param col integer
-- ---@param highlight string
-- ---@param timeout integer
-- M.highlight_hit = function(row, col, highlight, timeout)
--   M.set_highlight(row, col, highlight)
--   --TODO: fix clearing too many highlights, keeping hurt highlight is better
--   -- api.async.defer(function()
--   -- vim.api.nvim_buf_clear_namespace(bufnr, namespace, row - 1, row)
--   -- end, timeout)
-- end

return M
