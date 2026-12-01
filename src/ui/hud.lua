-- Thanh trạng thái trên cùng: máu, linh khí, cảnh giới, linh thạch + banner tên khu vực.
local Font = require("src.core.font")
local Sprite = require("src.core.sprite")
local Palette = require("src.core.palette")

local Hud = {}
Hud.__index = Hud

function Hud.new() return setmetatable({ bannerText = nil, bannerT = 0 }, Hud) end

function Hud:banner(text, duration)
  self.bannerText = text
  self.bannerT = duration or 2.2
end

function Hud:update(dt)
  if self.bannerT > 0 then self.bannerT = self.bannerT - dt end
end

local function bar(x, y, w, h, frac, fill, back)
  love.graphics.setColor(Palette.k)
  love.graphics.rectangle("fill", x - 1, y - 1, w + 2, h + 2)
  love.graphics.setColor(back)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(fill)
  love.graphics.rectangle("fill", x, y, math.floor(w * math.max(0, math.min(1, frac)) + 0.5), h)
  love.graphics.setColor(1, 1, 1, 1)
end

function Hud:draw(player)
  love.graphics.setColor(0.1, 0.11, 0.17, 0.75)
  love.graphics.rectangle("fill", 0, 0, 256, 16)
  love.graphics.setColor(1, 1, 1, 1)

  -- Máu
  Sprite.draw("heart", 3, 2)
  bar(13, 3, 46, 4, player.hp / player.maxHp, Palette.r, Palette.R)
  -- Linh khí
  local r = player:realmData()
  local need = r.qi == math.huge and 1 or r.qi
  bar(13, 10, 46, 2, r.qi == math.huge and 1 or player.qi / need, Palette.C, Palette.U)

  -- Cảnh giới
  Font.shadow(r.name .. " · " .. r.stage, 66, -1, Palette.y)

  -- Linh thạch
  local txt = tostring(player.stones)
  local w = Font.normal:getWidth(txt)
  Sprite.draw("stone", 252 - w - 10, 4)
  Font.shadow(txt, 252 - w, -1, Palette.w)

  -- Banner tên khu vực
  if self.bannerT > 0 and self.bannerText then
    local a = math.min(1, self.bannerT * 2)
    local tw = Font.normal:getWidth(self.bannerText) + 12
    local x = math.floor((256 - tw) / 2)
    love.graphics.setColor(0.1, 0.11, 0.17, 0.7 * a)
    love.graphics.rectangle("fill", x, 22, tw, 16)
    Font.shadow(self.bannerText, x, 21, { 1, 1, 1, a }, nil, tw, "center")
  end
end

return Hud
