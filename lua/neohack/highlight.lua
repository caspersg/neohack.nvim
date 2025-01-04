local Def = require("neohack.def")
local M = {}

---comment
---@param instance Entity
---@return string
M.create_highlight = function(instance)
  local colour = M.generate_colour(instance)
  local highlight_group = instance.name:gsub("[^%w]", "_")
  -- print("highlight_group", "'" .. highlight_group .. "'")
  vim.api.nvim_command("highlight " .. highlight_group .. " guifg=" .. colour)
  return highlight_group
end

--- Convert a number to a value between 0 and 255 for color calculation
--- @param num number
--- @return number
local function normalize(num, max_value)
  if not num then
    return 0
  end
  return math.floor((num / max_value) * 255)
end

--- Generate a color based on the values of a Def
--- @param entity Entity
--- @return string
M.generate_colour = function(entity)
  -- add type offsets
  local redOffset = 0
  local greenOffset = 0
  local blueOffset = 0
  if entity.type == Def.DefType.item then
    greenOffset = 60
    blueOffset = 20
    redOffset = -10
  elseif entity.type == Def.DefType.enemy then
    redOffset = 60
    blueOffset = 20
    greenOffset = -20
  elseif entity.type == Def.DefType.terrain then
    blueOffset = 60
    redOffset = 20
    greenOffset = 10
  end

  -- Normalize attributes to create RGB values
  local greenAmount = normalize(
    greenOffset + normalize(entity.attributes.health or 0, 10) + normalize(entity.attributes.durability or 0, 10) * 0.4,
    255
  )
  local redAmount = normalize(
    redOffset + normalize(entity.attributes.damage or 0, 10) + normalize(entity.attributes.hit_rate or 1, 1) * 0.4,
    255
  )
  local blueAmount = normalize(
    blueOffset
      + normalize(entity.attributes.randomness or 0, 1) * 0.3
      + normalize(entity.attributes.vision or 10, 1) * 0.4,
    255
  )

  -- Calculate RGB values
  local red = math.min(255, redAmount)
  local green = math.min(255, greenAmount)
  local blue = math.min(255, blueAmount)

  -- Convert RGB to hex
  local color = string.format("#%02X%02X%02X", red, green, blue)
  return color
end

return M
