-- Màn hình tiêu đề.
local State = require("src.core.state")
local Input = require("src.core.input")
local Font = require("src.core.font")
local Palette = require("src.core.palette")
local Audio = require("src.core.audio")
local World = require("src.world.world")
local Strings = require("src.data.strings")

local Title = {}

function Title:enter()
  self.t = 0
  local world = World.new()
  self.room = world:load(world:start())
  self.motes = {}
  for i = 1, 40 do
    self.motes[i] = { x = love.math.random() * 256, y = love.math.random() * 192, s = 6 + love.math.random() * 14 }
  end
end

function Title:update(dt)
  self.t = self.t + dt
  for _, m in ipairs(self.motes) do
    m.y = m.y - m.s * dt
    m.x = m.x + math.sin(self.t + m.s) * 4 * dt
    if m.y < -2 then m.y, m.x = 194, love.math.random() * 256 end
  end
  if self.t > 0.2 and (Input.pressed("attack") or Input.pressed("pause")) then
    Audio.play("chest")
    State.switch(require("src.states.play"))
  end
end

function Title:draw()
  self.room:draw(0, 0, self.t)
  love.graphics.setColor(0.1, 0.11, 0.17, 0.65)
  love.graphics.rectangle("fill", 0, 0, 256, 192)

  -- Linh khí bay lên
  for _, m in ipairs(self.motes) do
    love.graphics.setColor(Palette.C[1], Palette.C[2], Palette.C[3], 0.8)
    love.graphics.rectangle("fill", math.floor(m.x), math.floor(m.y), 1, 1)
  end
  love.graphics.setColor(1, 1, 1, 1)

  local bob = math.floor(math.sin(self.t * 2) * 2)
  Font.shadow(Strings.title, 0, 50 + bob, Palette.y, Font.big, 256, "center")
  Font.shadow(Strings.subtitle, 0, 84, Palette.C, nil, 256, "center")
  if math.floor(self.t * 2) % 2 == 0 then
    Font.shadow(Strings.pressStart, 0, 140, Palette.w, nil, 256, "center")
  end
end

return Title
