-- Font VT323 (OFL) — font pixel có đủ dấu tiếng Việt.
local Font = {}

local PATH = "assets/fonts/VT323-Regular.ttf"

function Font.load()
  Font.normal = love.graphics.newFont(PATH, 16, "mono")
  Font.big = love.graphics.newFont(PATH, 32, "mono")
  Font.normal:setFilter("nearest", "nearest")
  Font.big:setFilter("nearest", "nearest")
  love.graphics.setFont(Font.normal)
end

-- In chữ có bóng đổ 1px cho dễ đọc trên nền rối
function Font.shadow(text, x, y, color, font, limit, align)
  font = font or Font.normal
  love.graphics.setFont(font)
  love.graphics.setColor(0.1, 0.11, 0.17, 1)
  if limit then
    love.graphics.printf(text, x + 1, y + 1, limit, align or "left")
  else
    love.graphics.print(text, x + 1, y + 1)
  end
  love.graphics.setColor(color or { 1, 1, 1, 1 })
  if limit then
    love.graphics.printf(text, x, y, limit, align or "left")
  else
    love.graphics.print(text, x, y)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

return Font
