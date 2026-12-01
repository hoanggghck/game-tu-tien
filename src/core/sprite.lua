-- Dựng ảnh pixel từ mảng chuỗi (xem src/data/sprites.lua).
-- Ưu điểm: không cần file ảnh, agent/người đều sửa được bằng text, diff rõ ràng.
-- Muốn dùng file PNG sau này: thêm Sprite.loadFile(name, path) — phần còn lại không đổi.
local Palette = require("src.core.palette")

local Sprite = { img = {} }

function Sprite.build(rows, name)
  local h = #rows
  local w = #rows[1]
  local data = love.image.newImageData(w, h)
  for y = 1, h do
    local row = rows[y]
    assert(#row == w, ("sprite '%s': hàng %d dài %d ký tự, cần %d"):format(name, y, #row, w))
    for x = 1, w do
      local ch = row:sub(x, x)
      local c = Palette[ch]
      if c then
        data:setPixel(x - 1, y - 1, c[1], c[2], c[3], 1)
      elseif ch ~= "." then
        error(("sprite '%s': ký tự '%s' không có trong palette"):format(name, ch))
      end
    end
  end
  local img = love.graphics.newImage(data)
  img:setFilter("nearest", "nearest")
  return img
end

function Sprite.load(defs)
  for name, rows in pairs(defs) do
    Sprite.img[name] = Sprite.build(rows, name)
  end
end

function Sprite.loadFile(name, path)
  local img = love.graphics.newImage(path)
  img:setFilter("nearest", "nearest")
  Sprite.img[name] = img
end

function Sprite.get(name)
  local img = Sprite.img[name]
  assert(img, "thiếu sprite: " .. tostring(name))
  return img
end

-- Vẽ, làm tròn toạ độ để pixel không bị nhoè
function Sprite.draw(name, x, y, r, sx, sy, ox, oy)
  love.graphics.draw(Sprite.get(name), math.floor(x + 0.5), math.floor(y + 0.5), r or 0, sx or 1, sy or 1, ox or 0, oy or 0)
end

return Sprite
