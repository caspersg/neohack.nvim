local Def = require("neohack.def")
local constant_defs = require("neohack.constant_defs")
local api = require("neohack.api")

---@class RGB color
---@field red number
---@field green number
---@field blue number

local M = {}

---comment
---@param instance Entity
---@return string|RGB
M.create_entity_highlight = function(instance)
  local rgb = M.generate_rgb(instance)
  return api.render.create_color(instance.name, rgb)
end

---comment
---@param name string
---@param rgb table
---@return string|RGB
M.create_highlight_background = function(name, rgb)
  -- message.debug("highlight_group", name, color)
  return api.render.create_background_color(name, rgb)
end

--- Convert a number to a value between 0 and 255 for color calculation
--- @param num number
--- @return number
local function normalize(num, max_value)
  if not num then
    return 0
  end
  return math.max(0, math.floor((num / max_value) * 255))
end

--- Generate a color based on the values of a Def
--- @param entity Entity
--- @return table RGB values
M.generate_rgb = function(entity)
  -- add type offsets
  local redOffset = 0
  local greenOffset = 0
  local blueOffset = 0
  if entity.type == Def.DefType.item then
    greenOffset = 80
    blueOffset = 20
    redOffset = -10
  elseif entity.type == Def.DefType.enemy then
    redOffset = 80
    blueOffset = 20
    greenOffset = -20
  elseif entity.type == Def.DefType.terrain then
    blueOffset = 80
    redOffset = 40
    greenOffset = 30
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

  return {
    red = red,
    green = green,
    blue = blue,
  }
end

M.setup_highlights = function()
  M.create_highlight_background(constant_defs.hitting_highlight, {
    red = 143,
    green = 17,
    blue = 34,
  }) -- red bg
  M.create_highlight_background(constant_defs.missing_highlight, {
    red = 143,
    green = 99,
    blue = 17,
  }) -- orange bg
end

return M
