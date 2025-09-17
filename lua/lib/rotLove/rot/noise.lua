local ROT = require((...):gsub((".[^./\\]*"):rep(1) .. "$", ""))
---@class Noise
local Noise = ROT.Class:extend("Noise")

function Noise:get() end

return Noise
