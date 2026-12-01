-- Cảnh giới tu luyện. Đủ "qi" (linh khí) thì đột phá lên bậc kế tiếp.
--   qi    : linh khí cần để đột phá khỏi bậc này
--   maxHp : máu tối đa ở bậc này
--   atk   : sát thương kiếm
local R = {}

for i = 1, 9 do
  R[#R + 1] = {
    name = "Luyện Khí",
    stage = "Tầng " .. i,
    qi = 6 + i * 6,
    maxHp = 6 + math.floor((i - 1) / 3) * 2,
    atk = 1 + math.floor((i - 1) / 4),
  }
end

for i, s in ipairs({ "Sơ Kỳ", "Trung Kỳ", "Hậu Kỳ" }) do
  R[#R + 1] = { name = "Trúc Cơ", stage = s, qi = 80 + i * 30, maxHp = 12 + i * 2, atk = 3 + math.floor(i / 2) }
end

R[#R + 1] = { name = "Kim Đan", stage = "Sơ Kỳ", qi = math.huge, maxHp = 20, atk = 5 }

return R
