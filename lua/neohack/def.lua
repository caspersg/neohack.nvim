--- @class Def
--- @field type string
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
--- @field inscription nil | Spell -- a spell written on the item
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
  -- TODO: hit speed
  instance.hit_rate = args.hit_rate

  -- TODO: speed opposite of weight
  instance.moves = args.moves
  instance.randomness = args.randomness
  instance.vision = args.vision
  instance.inscription = args.inscription
  return instance
end

---comment
---@return string description
function Def:look()
  return self.char
    .. ":"
    .. self.name
    .. " health:"
    .. (self.health or 0)
    .. " durability:"
    .. (self.durability or 0)
    .. " damage:"
    .. (self.damage or 0)
    .. " hit_rate:"
    .. (self.hit_rate or 0)
    .. " randomness:"
    .. (self.randomness or 0)
    .. " vision:"
    .. (self.vision or 0)
    .. " inscription:"
    .. (self.inscription and self.inscription.inscription or "")
end

-- enum of Def type values
Def.DefType = {
  terrain = "terrain",
  item = "item",
  enemy = "enemy",
  friend = "friend",
  floor = "floor",
}

return Def
