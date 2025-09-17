local ROT = require((...):gsub((".[^./\\]*"):rep(1) .. "$", ""))

---@class Map:Class
local Map = ROT.Class:extend("Map")

Map.DEFAULT_WIDTH = 80
Map.DEFAULT_HEIGHT = 24

function Map:init(width, height)
    self._width = width or Map.DEFAULT_WIDTH
    self._height = height or Map.DEFAULT_HEIGHT
end

function Map:create() end

function Map:_fillMap(value)
    local map = {}
    for x = 1, self._width do
        map[x] = {}
        for y = 1, self._height do
            map[x][y] = value
        end
    end
    return map
end

return Map
