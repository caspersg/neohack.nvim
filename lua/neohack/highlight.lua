local Def = require("neohack.def")
local api = require("neohack.api")
local utils = require("neohack.utils")

---@class RGB color
---@field red number
---@field green number
---@field blue number
---@field alpha number|nil

local M = {
  ---@type Highlight
  missing_highlight = nil,
  ---@type Highlight
  hitting_highlight = nil,
}

---comment
---@param instance Entity
---@return Highlight|nil
M.create_entity_highlight = function(instance)
  local rgb = M.generate_rgb(instance)
  if rgb then
    return api.render.create_color(instance.name, rgb)
  else
    return nil
  end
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
--- @return table|nil RGB values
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
    return nil
    -- blueOffset = 80
    -- redOffset = 40
    -- greenOffset = 30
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
  local red = utils.bounded(redAmount, 0, 255)
  local green = utils.bounded(greenAmount, 0, 255)
  local blue = utils.bounded(blueAmount, 0, 255)

  return {
    red = red,
    green = green,
    blue = blue,
  }
end

M.setup_highlights = function()
  M.hitting_highlight = api.render.create_background_color("NeoHack_hitting", {
    red = 143,
    green = 17,
    blue = 34,
  }) -- red bg
  M.missing_highlight = api.render.create_background_color("NeoHack_missing", {
    red = 143,
    green = 99,
    blue = 17,
  }) -- orange bg
end

return M
