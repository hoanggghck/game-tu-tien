-- Màn hình ảo 256x192 (4:3), vẽ vào canvas rồi phóng to theo bội số nguyên.
-- Trên Brick (1024x768) => scale x4 vừa khít, pixel sắc nét.
local Screen = {
  W = 256,
  H = 192,
  scale = 1,
  ox = 0,
  oy = 0,
}

function Screen.init()
  Screen.canvas = love.graphics.newCanvas(Screen.W, Screen.H)
  Screen.canvas:setFilter("nearest", "nearest")
  Screen.resize(love.graphics.getDimensions())
end

function Screen.resize(w, h)
  local s = math.min(w / Screen.W, h / Screen.H)
  if s >= 1 then s = math.floor(s) end
  Screen.scale = s
  Screen.ox = math.floor((w - Screen.W * s) / 2)
  Screen.oy = math.floor((h - Screen.H * s) / 2)
end

function Screen.begin()
  love.graphics.setCanvas(Screen.canvas)
  love.graphics.clear(0, 0, 0, 1)
  love.graphics.setColor(1, 1, 1, 1)
end

function Screen.finish()
  love.graphics.setCanvas()
  love.graphics.clear(0, 0, 0, 1)
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(Screen.canvas, Screen.ox, Screen.oy, 0, Screen.scale, Screen.scale)
end

return Screen
