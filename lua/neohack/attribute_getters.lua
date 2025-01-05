local M = {}

M.vision = function(item)
  return item and item.attributes.vision or 0
end

M.randomness = function(item)
  return item and item.attributes.randomness or 0
end

M.hit_rate = function(item)
  return item and item.attributes.hit_rate or 0
end

M.durability = function(item)
  return item and item.attributes.durability or 0
end

return M
