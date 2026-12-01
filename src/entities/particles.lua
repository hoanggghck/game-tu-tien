-- Hạt hiệu ứng đơn giản (lá cỏ, khói yêu thú tan, linh khí đột phá).
local Palette = require("src.core.palette")

local Particles = {}
Particles.__index = Particles

function Particles.new() return setmetatable({ list = {} }, Particles) end

-- colors: danh sách ký tự palette
function Particles:burst(x, y, n, colors, speed, life)
  for _ = 1, n do
    local a = love.math.random() * math.pi * 2
    local s = (speed or 40) * (0.4 + love.math.random() * 0.6)
    self.list[#self.list + 1] = {
      x = x, y = y, vx = math.cos(a) * s, vy = math.sin(a) * s,
      life = (life or 0.4) * (0.6 + love.math.random() * 0.4),
      c = Palette[colors[love.math.random(#colors)]],
    }
  end
end

-- Vòng linh khí bay lên (khi đột phá)
function Particles:rise(x, y, n)
  for _ = 1, n do
    self.list[#self.list + 1] = {
      x = x + (love.math.random() - 0.5) * 16, y = y + love.math.random() * 8,
      vx = 0, vy = -20 - love.math.random() * 30,
      life = 0.8 + love.math.random() * 0.5,
      c = Palette[love.math.random() < 0.5 and "C" or "w"],
    }
  end
end

function Particles:update(dt)
  for i = #self.list, 1, -1 do
    local p = self.list[i]
    p.life = p.life - dt
    if p.life <= 0 then
      table.remove(self.list, i)
    else
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      p.vx, p.vy = p.vx * 0.9, p.vy * 0.92
    end
  end
end

function Particles:draw(ox, oy)
  for _, p in ipairs(self.list) do
    love.graphics.setColor(p.c[1], p.c[2], p.c[3], math.min(1, p.life * 4))
    love.graphics.rectangle("fill", math.floor(ox + p.x), math.floor(oy + p.y), 1, 1)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function Particles:clear() self.list = {} end

return Particles
