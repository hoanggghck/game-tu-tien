-- Thua: đè lên màn chơi, nhấn A để hồi sinh ở phòng xuất phát.
local State = require("src.core.state")
local Input = require("src.core.input")
local Font = require("src.core.font")
local Palette = require("src.core.palette")
local Strings = require("src.data.strings")

local GameOver = {}

function GameOver:enter(play)
  self.play = play
  self.t = 0
end

function GameOver:update(dt)
  self.t = self.t + dt
  if self.t > 0.8 and Input.pressed("attack") then
    State.pop()
    self.play:respawn()
  end
end

function GameOver:draw()
  local a = math.min(0.85, self.t * 1.5)
  love.graphics.setColor(0.27, 0.05, 0.1, a)
  love.graphics.rectangle("fill", 0, 0, 256, 192)
  if self.t > 0.4 then
    Font.shadow(Strings.gameOver, 0, 70, Palette.r, Font.big, 256, "center")
    Font.shadow(Strings.retry, 0, 120, Palette.w, nil, 256, "center")
  end
end

return GameOver
