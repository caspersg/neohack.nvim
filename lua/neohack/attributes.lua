local M = {}

M.vision = function(item)
  return item and item.vision.vision or 0
end

M.randomness = function(item)
  return item and item.decision.randomness or 0
end

M.hit_rate = function(item)
  return item and item.combat.hit_rate or 0
end

M.durability = function(item)
  return item and item.combat.durability or 0
end

return M
