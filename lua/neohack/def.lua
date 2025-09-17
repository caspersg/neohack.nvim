--- @class Def
--- @field type "terrain" | "item" | "enemy" | "friend" | "floor" | "player"
--- @field block_vision boolean
--- @field char string
--- @field name string
--- @field health nil | number
--- @field durability nil | number
--- @field damage nil | number
--- @field hit_rate nil | number -- how accurate entity is as a weapon
--- @field moves nil | Move[] -- the moves this entity can make
--- @field randomness nil | number -- how chaotic entity is
--- @field vision nil | number -- how well entity can see movements and attacks
--- @field speed nil | number -- how often a move can be made
--- @field view_distance  number
--- @field spell nil | Spell -- a spell written on the item
local Def = {}
Def.__index = Def

--- @class DefArgs
--- @field type "terrain" | "item" | "enemy" | "friend" | "floor" | "player"
--- @field block_vision boolean
--- @field char string
--- @field name string
--- @field health nil | number
--- @field durability nil | number
--- @field damage nil | number
--- @field hit_rate nil | number -- how accurate entity is as a weapon
--- @field moves nil | Move[] -- the moves this entity can make
--- @field randomness nil | number -- how chaotic entity is
--- @field vision nil | number -- how well entity can see movements and attacks
--- @field speed nil | number -- how often a move can be made
--- @field view_distance  number
--- @field spell nil | Spell -- a spell written on the item

---comment
---@param args DefArgs
---@return Def
function Def.new(args)
  local instance = setmetatable({}, Def)
  instance.type = args.type
  instance.block_vision = args.block_vision
  instance.char = args.char

  instance.name = args.name
  instance.health = args.health
  instance.durability = args.durability
  instance.damage = args.damage
  -- TODO: hit speed
  instance.hit_rate = args.hit_rate

  -- TODO: speed opposite of weight
  instance.moves = args.moves
  instance.randomness = args.randomness
  instance.vision = args.vision
  instance.speed = args.speed
  instance.view_distance = args.view_distance
  instance.spell = args.spell
  return instance
end

-- enum of Def type values
Def.DefType = {
  terrain = "terrain",
  item = "item",
  enemy = "enemy",
  friend = "friend",
  floor = "floor",
  player = "player",
}

return Def
