-- Bảng màu dùng chung cho mọi sprite (dựa trên Sweetie-16 + vài màu da/gỗ).
-- Mỗi ký tự trong sprite (src/data/sprites.lua) tra màu ở đây.
-- Ký tự "." = trong suốt.
local hex = {
  k = "1a1c2c", -- viền đen
  n = "333c57", -- tóc / bóng tối
  E = "566c86", -- xám đậm
  e = "94b0c2", -- xám nhạt
  w = "f4f4f4", -- trắng (đạo bào)
  r = "b13e53", -- đỏ
  R = "6e2639", -- đỏ đậm
  o = "ef7d57", -- cam
  y = "ffcd75", -- vàng
  g = "a7f070", -- xanh lá nhạt
  G = "38b764", -- xanh lá
  D = "257179", -- xanh lá đậm
  C = "73eff7", -- xanh ngọc nhạt (linh khí)
  c = "41a6f6", -- xanh dương nhạt
  u = "3b5dc9", -- xanh dương
  U = "29366f", -- xanh dương đậm
  p = "5d275d", -- tím
  s = "f2c79a", -- da / cát
  S = "c98a5e", -- da tối
  b = "8a5a3b", -- gỗ
  B = "4e3227", -- gỗ đậm
}

local Palette = {}
for ch, h in pairs(hex) do
  Palette[ch] = {
    tonumber(h:sub(1, 2), 16) / 255,
    tonumber(h:sub(3, 4), 16) / 255,
    tonumber(h:sub(5, 6), 16) / 255,
  }
end

return Palette
