-- Người chơi: di chuyển 4 hướng, vung kiếm, nhận sát thương, tu luyện.
local Entity = require("src.entities.entity")
local Collision = require("src.world.collision")
local Input = require("src.core.input")
local Sprite = require("src.core.sprite")
local Audio = require("src.core.audio")
local Util = require("src.core.util")
local Realms = require("src.data.realms")

local Player = setmetatable({}, { __index = Entity })
Player.__index = Player

local SPEED = 72
local ATTACK_TIME = 0.24
local INVULN_TIME = 1.0
local KNOCK_TIME = 0.15
local KNOCK_SPEED = 150
local SWORD_REACH = { 5, 10, 15 } -- các điểm dọc lưỡi kiếm để kiểm tra trúng

function Player.new()
  local self = setmetatable({}, Player)
  Entity.init(self, 0, 0)
  self.isPlayer = true
  self.hitbox = { x = 3, y = 8, w = 10, h = 8 }
  self.facing = "down"
  self.animT = 0
  self.moving = false
  self.attackT = 0
  self.hitThisSwing = {}
  self.invuln = 0
  self.knockT, self.kvx, self.kvy = 0, 0, 0

  -- Tu luyện
  self.realm = 1
  self.qi = 0
  self.stones = 0
  self.bonusAtk = 0
  self:applyRealm(true)
  return self
end

function Player:realmData() return Realms[self.realm] end

function Player:applyRealm(refill)
  local r = self:realmData()
  self.maxHp = r.maxHp
  self.atk = r.atk + self.bonusAtk
  if refill or not self.hp then self.hp = self.maxHp end
end

-- Trả về true nếu vừa đột phá
function Player:gainQi(n)
  self.qi = self.qi + n
  local broke = false
  while self.realm < #Realms and self.qi >= self:realmData().qi do
    self.qi = self.qi - self:realmData().qi
    self.realm = self.realm + 1
    self:applyRealm(true)
    broke = true
  end
  if broke then Audio.play("levelup") end
  return broke
end

function Player:heal(n) self.hp = math.min(self.maxHp, self.hp + n) end

function Player:attacking() return self.attackT > 0 end

-- Góc lưỡi kiếm hiện tại (0 = hướng lên, theo chiều kim đồng hồ)
function Player:swordAngle()
  local d = Util.DIR[self.facing]
  local base = math.atan2(d[1], -d[2])
  local t = 1 - self.attackT / ATTACK_TIME
  return base - 1.7 + 2.9 * t
end

function Player:swordPivot()
  local d = Util.DIR[self.facing]
  return self.x + 8 + d[1] * 3, self.y + 10 + d[2] * 2
end

-- Các điểm trên lưỡi kiếm (để play state kiểm tra trúng địch / chém cỏ)
function Player:swordPoints()
  local a = self:swordAngle()
  local px, py = self:swordPivot()
  local pts = {}
  for i, r in ipairs(SWORD_REACH) do
    pts[i] = { px + math.sin(a) * r, py - math.cos(a) * r }
  end
  return pts
end

-- Ô ngay trước mặt (để tương tác: mở rương...)
function Player:facingTile()
  local cx, cy = self:center()
  local d = Util.DIR[self.facing]
  return math.floor((cx + d[1] * 10) / 16), math.floor((cy + d[2] * 10) / 16)
end

function Player:hurt(dmg, fromX, fromY)
  if self.invuln > 0 or self.hp <= 0 then return false end
  self.hp = math.max(0, self.hp - dmg)
  self.invuln = INVULN_TIME
  self.flash = 0.12
  local cx, cy = self:center()
  local nx, ny = Util.normalize(cx - fromX, cy - fromY)
  if nx == 0 and ny == 0 then ny = 1 end
  self.knockT, self.kvx, self.kvy = KNOCK_TIME, nx * KNOCK_SPEED, ny * KNOCK_SPEED
  Audio.play("hurt")
  return true
end

function Player:startAttack()
  self.attackT = ATTACK_TIME
  self.hitThisSwing = {}
  Audio.play("swing")
end

function Player:update(dt, room)
  self.invuln = math.max(0, self.invuln - dt)
  self.flash = math.max(0, self.flash - dt)

  if self.knockT > 0 then
    self.knockT = self.knockT - dt
    Collision.move(room, self, self.kvx * dt, self.kvy * dt)
    return
  end

  if self.attackT > 0 then
    self.attackT = math.max(0, self.attackT - dt)
    return
  end

  local ix, iy = Input.axis()
  self.moving = ix ~= 0 or iy ~= 0
  if self.moving then
    -- Ưu tiên giữ hướng đang nhìn nếu vẫn đang bấm hướng đó (đi chéo không đổi mặt)
    local keep = (self.facing == "left" and ix < 0) or (self.facing == "right" and ix > 0)
      or (self.facing == "up" and iy < 0) or (self.facing == "down" and iy > 0)
    if not keep then
      if ix ~= 0 then self.facing = ix < 0 and "left" or "right" else self.facing = iy < 0 and "up" or "down" end
    end
    local nx, ny = Util.normalize(ix, iy)
    Collision.move(room, self, nx * SPEED * dt, ny * SPEED * dt, 6)
    self.animT = self.animT + dt
  else
    self.animT = 0
  end
end

function Player:spriteName()
  local frame = (self.moving and math.floor(self.animT * 8) % 2 == 1) and 2 or 1
  if self.facing == "up" then return "hero_up_" .. frame end
  if self.facing == "down" then return "hero_down_" .. frame end
  return "hero_side_" .. frame
end

function Player:drawSword(ox, oy)
  if not self:attacking() then return end
  local px, py = self:swordPivot()
  Sprite.draw("sword", ox + px, oy + py, self:swordAngle(), 1, 1, 8, 14)
end

function Player:draw(ox, oy)
  ox, oy = ox or 0, oy or 0
  -- Nháy nhấp nháy khi bất tử tạm thời
  if self.invuln > 0 and math.floor(self.invuln * 20) % 2 == 0 then return end

  if self.facing == "up" then self:drawSword(ox, oy) end

  local sh = self.flash > 0 and Entity.flashShader() or nil
  if sh then love.graphics.setShader(sh) end
  if self.facing == "left" then
    Sprite.draw(self:spriteName(), ox + self.x + 16, oy + self.y, 0, -1, 1)
  else
    Sprite.draw(self:spriteName(), ox + self.x, oy + self.y)
  end
  if sh then love.graphics.setShader() end

  if self.facing ~= "up" then self:drawSword(ox, oy) end
end

return Player
