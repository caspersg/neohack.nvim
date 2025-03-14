local utils = require("neohack.utils")

function love.draw()
  local key = utils.random_key({ a = 1, b = 2 })
  love.graphics.print("Hello World " .. key, 400, 300)
end
