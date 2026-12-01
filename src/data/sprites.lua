-- Toàn bộ pixel art dạng text. Mỗi ký tự = 1 pixel, màu tra ở src/core/palette.lua.
-- "." = trong suốt. Mọi hàng trong một sprite phải cùng độ dài (có assert kiểm tra).
-- Quy ước kích thước: tile/nhân vật 16x16, icon HUD 8x8.

local S = {}

-- Dịch mỗi hàng sang trái n ký tự (dùng tạo frame 2 cho tile động như nước)
local function shift(rows, n)
  local out = {}
  for i, r in ipairs(rows) do
    out[i] = r:sub(n + 1) .. r:sub(1, n)
  end
  return out
end

------------------------------------------------------------------ NHÂN VẬT CHÍNH
-- Thiếu niên tu sĩ: tóc búi, đạo bào trắng viền xanh.
local heroLegsA = { "....kBBkkBBk....", "....kkk..kkk...." }
local heroLegsB = { "....kBBk.kBBk...", ".....kk...kkk..." }

local heroDownTop = {
  "................",
  "......kkkk......",
  ".....knnnnk.....",
  "....kknnnnkk....",
  "...knnnnnnnnk...",
  "...knnnnnnnnk...",
  "..knnssssssnnk..",
  "..knskssssksnk..",
  "...kssssssssk...",
  "...kwwwuuwwwk...",
  "..kswwwuuwwwsk..",
  "..kswwwwwwwwsk..",
  "...kUUUUUUUUk...",
  "...kwwweewwwk...",
}

local heroUpTop = {
  "................",
  "......kkkk......",
  ".....knnnnk.....",
  "....kknnnnkk....",
  "...knnnnnnnnk...",
  "...knnnnnnnnk...",
  "..knnnnnnnnnnk..",
  "..knnnnnnnnnnk..",
  "...knnnnnnnnk...",
  "...kwwwwwwwwk...",
  "..kswwwwwwwwsk..",
  "..kswwwwwwwwsk..",
  "...kUUUUUUUUk...",
  "...kwwweewwwk...",
}

local heroSideTop = {
  "................",
  ".....kkkk.......",
  "....knnnnk......",
  "...kknnnnkk.....",
  "..knnnnnnnnk....",
  "..knnnnnnssk....",
  "..knnnnssksk....",
  "..knnnsssssk....",
  "...knnssssk.....",
  "...kwwuwwk......",
  "...kwwuwwsk.....",
  "...kwwwwwwk.....",
  "...kUUUUUUk.....",
  "...kwwweewk.....",
}
local sideLegsA = { "....kBBkBBk.....", "....kkk.kkk....." }
local sideLegsB = { "...kBBk..kBBk...", "...kkk....kkk..." }

local function join(top, legs)
  local out = {}
  for i, r in ipairs(top) do out[i] = r end
  for _, r in ipairs(legs) do out[#out + 1] = r end
  return out
end

S.hero_down_1 = join(heroDownTop, heroLegsA)
S.hero_down_2 = join(heroDownTop, heroLegsB)
S.hero_up_1 = join(heroUpTop, heroLegsA)
S.hero_up_2 = join(heroUpTop, heroLegsB)
S.hero_side_1 = join(heroSideTop, sideLegsA) -- quay phải; quay trái = lật ngang
S.hero_side_2 = join(heroSideTop, sideLegsB)

-- Kiếm (mũi hướng lên, chuôi ở dưới). Gốc xoay: (8, 14)
S.sword = {
  ".......kk.......",
  "......kwwk......",
  "......kwek......",
  "......kwek......",
  "......kwek......",
  "......kwek......",
  "......kwek......",
  "......kwek......",
  "......kwek......",
  "....kkyyyykk....",
  "....kyyyyyyk....",
  "....kkkUUkkk....",
  "......kUUk......",
  "......kUUk......",
  "......kyyk......",
  ".......kk.......",
}

------------------------------------------------------------------ YÊU THÚ
-- Thủy Nê Yêu (slime nước)
S.slime = {
  "................",
  "................",
  "................",
  "................",
  "................",
  "......kkkk......",
  "....kkccuukk....",
  "...kcwcuuuuuk...",
  "..kcwwuuuuuuuk..",
  "..kuuwkuuwkuuk..",
  "..kuuuuuuuuuuk..",
  "..kUuuuuuuuuUk..",
  "...kUUuuuuUUk...",
  "....kkkkkkkk....",
  "................",
  "................",
}

-- Thạch Giáp Trùng (bọ giáp đá, lao thẳng khi thấy người)
S.beetle = {
  "................",
  "................",
  "......k..k......",
  ".......kk.......",
  ".....kkrrkk.....",
  "..k.krrrrrrk.k..",
  "...kkwkrrkwkk...",
  "..kooooooooook..",
  ".kkooyooooyookk.",
  "..kooooooooook..",
  ".kkoRoooooRookk.",
  "..kooooooooook..",
  "..k.kRRRRRRk.k..",
  ".....kkkkkk.....",
  "................",
  "................",
}

------------------------------------------------------------------ TILE
S.grass = {
  "GGGGGGGGGGGGGGGG",
  "GGGGGGGGGGGGGgGG",
  "GGgGGGGGGGGGGDGG",
  "GGDGGGGGGGGGGGGG",
  "GGGGGGGGgGGGGGGG",
  "GGGGGGGgDgGGGGGG",
  "GGGGGGGGGGGGGGGG",
  "GgGGGGGGGGGGGGGG",
  "GDGGGGGGGGGGgGGG",
  "GGGGGGGGGGGGDGGG",
  "GGGGGgGGGGGGGGGG",
  "GGGGgDgGGGGGGGGG",
  "GGGGGGGGGGGGGGGG",
  "GGGGGGGGGGGgGGGG",
  "GGGGGGGGGGgDgGGG",
  "GGGGGGGGGGGGGGGG",
}

S.path = {
  "ssssssssssssssss",
  "ssSsssssssssssys",
  "sssssssssSssssss",
  "ssssssysssssssss",
  "ssssssssssssSsss",
  "sSssssssssssssss",
  "ssssssssssysssss",
  "ssssssSsssssssss",
  "ssssssssssssssss",
  "ssysssssssssSsss",
  "ssssssssSsssssss",
  "sssssssssssssyss",
  "ssssSsssssssssss",
  "ssssssssssssssss",
  "sssssssysssSssss",
  "ssssssssssssssss",
}

S.water = {
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uucccuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuucccuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuCCcuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuucccu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuucccuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
  "uuuuuuuuuuuuuuuu",
}
S.water_2 = shift(S.water, 3)

S.flower = {
  "................",
  "..........y.....",
  ".........yoy....",
  "..........y.....",
  "..w.............",
  ".wyw............",
  "..w.....G.......",
  "........G.......",
  "................",
  "......w.........",
  ".....wrw........",
  "......w....G....",
  "...........G....",
  "................",
  "................",
  "................",
}

S.tree = {
  "....kkkkkkkk....",
  "..kkgGGGGGGGkk..",
  ".kgggGGGGGGGGDk.",
  ".kggGGGGGGGGGDk.",
  "kgGGGGGGgGGGGDDk",
  "kGGGGGGgggGGGDDk",
  "kGGGGGGGgGGGGDDk",
  "kGGgGGGGGGGGDDDk",
  "kGgggGGGGGGGDDDk",
  "kGGgGGGGGGGDDDDk",
  ".kGGGGGGGGDDDDk.",
  ".kDGGGGGDDDDDDk.",
  "..kkDDDDDDDDkk..",
  "....kkkbbkkk....",
  "......kbbk......",
  ".......kk.......",
}

-- Cỏ linh (chém được, có thể rơi linh thạch)
S.bush = {
  "................",
  "....kkk..kkk....",
  "...kgGGkkGgGk...",
  "..kgGGGGGGGGGk..",
  ".kgGGgGGGGgGGDk.",
  ".kGGgggGGgggGDk.",
  ".kGGGgGGGGgGGDk.",
  ".kGGGGGGGGGGDDk.",
  ".kDGGGgGGGGGDDk.",
  "..kDGGGGGGGDDk..",
  "...kDDDDDDDDk...",
  "....kkkkkkkk....",
  "................",
  "................",
  "................",
  "................",
}

S.rock = {
  "................",
  "................",
  "....kkkkkkk.....",
  "...keeeeeeek....",
  "..keewweeeeEk...",
  "..kewweeeeeEEk..",
  ".keeweeeeeeeEEk.",
  ".keeeeeeeeeEEEk.",
  ".keeeeeeeeEEEEk.",
  ".kEeeeeeeEEEEEk.",
  "..kEEeeEEEEEEk..",
  "...kkEEEEEEkk...",
  ".....kkkkkk.....",
  "................",
  "................",
  "................",
}

-- Bảo rương
S.chest = {
  "................",
  "................",
  "................",
  "..kkkkkkkkkkkk..",
  ".kbbbbbbbbbbbbk.",
  ".kbyybbbbbbyybk.",
  ".kkkkkkkkkkkkkk.",
  ".kBbbbbkkbbbbBk.",
  ".kBbbbkyykbbbBk.",
  ".kBbbbbkkbbbbBk.",
  ".kByybbbbbbyyBk.",
  ".kBBBBBBBBBBBBk.",
  "..kkkkkkkkkkkk..",
  "................",
  "................",
  "................",
}
S.chest_open = {
  "................",
  "................",
  "................",
  "..kkkkkkkkkkkk..",
  ".kbbbbbbbbbbbbk.",
  ".kkkkkkkkkkkkkk.",
  ".knnnnnnnnnnnnk.",
  ".kBbbbbbbbbbbBk.",
  ".kBbbbbbbbbbbBk.",
  ".kBbbbbbbbbbbBk.",
  ".kByybbbbbbyyBk.",
  ".kBBBBBBBBBBBBk.",
  "..kkkkkkkkkkkk..",
  "................",
  "................",
  "................",
}

------------------------------------------------------------------ VẬT PHẨM / ICON 8x8
S.stone = { -- Linh thạch
  "...kk...",
  "..kCCk..",
  ".kCCwCk.",
  "kCwCCcCk",
  "kCCCCcck",
  ".kCccck.",
  "..kcck..",
  "...kk...",
}
S.pill = { -- Hồi Huyết Đan
  "........",
  "..kkkk..",
  ".krrwrk.",
  ".krwrrk.",
  ".krrrRk.",
  ".kRrRRk.",
  "..kkkk..",
  "........",
}
S.heart = {
  ".kk.kk..",
  "krrkrrk.",
  "krwrrrk.",
  "krrrrrk.",
  ".krrrk..",
  "..krk...",
  "...k....",
  "........",
}

return S
