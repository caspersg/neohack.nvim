--- @class Def
--- @field type string
--- @field block_vision boolean
--- @field char string
--- @field name string
--- @field health nil | number
--- @field durability nil | number
--- @field damage nil | number
--- @field hit_rate nil | number
--- @field moves nil | fun(entity: Entity): Move[] -- the moves this entity can make
--- @field randomness nil | number
local Def = {}
Def.__index = Def

function Def.new(args)
  local instance = setmetatable({}, Def)
  instance.type = args.type
  instance.block_vision = args.block_vision
  instance.char = args.char

  instance.name = args.name
  instance.health = args.health
  instance.durability = args.durability
  instance.damage = args.damage
  instance.hit_rate = args.hit_rate

  instance.moves = args.moves
  instance.randomness = args.randomness
  -- TODO: add per entity highlight
  return instance
end

return Def
