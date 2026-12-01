-- Lớp cơ sở cho yêu thú. Yêu thú mới: tạo file kế thừa Enemy,
-- ghi đè :think(dt, room, player) và :drawBody(ox, oy), rồi đăng ký ở enemies.lua.
local Entity = require("src.entities.entity")
local Collision = require("src.world.collision")
local Util = require("src.core.util")
local Audio = require("src.core.audio")

local Enemy = setmetatable({}, { __index = Entity })
Enemy.__index = Enemy

Enemy.KNOCK_TIME = 0.15
Enemy.KNOCK_SPEED = 140

-- stats: { hp, atk, qi, drops = { {item, chance}, ... } }
function Enemy.init(self, x, y, stats)
  Entity.init(self, x, y)
  self.hp = stats.hp
  self.atk = stats.atk
  self.qi = stats.qi
  self.drops = stats.drops or {}
  self.kind = stats.kind
  self.knockT, self.kvx, self.kvy = 0, 0, 0
  self.t = love.math.random() * 10
  return self
end

-- Trả về true nếu chết
function Enemy:damage(n, fromX, fromY)
  self.hp = self.hp - n
  self.flash = 0.12
  local cx, cy = self:center()
  local nx, ny = Util.normalize(cx - fromX, cy - fromY)
  self.knockT, self.kvx, self.kvy = Enemy.KNOCK_TIME, nx * Enemy.KNOCK_SPEED, ny * Enemy.KNOCK_SPEED
  if self.hp <= 0 then
    self.dead = true
    Audio.play("die")
    return true
  end
  Audio.play("hit")
  return false
end

function Enemy:update(dt, room, player)
  self.t = self.t + dt
  self.flash = math.max(0, self.flash - dt)
  if self.knockT > 0 then
    self.knockT = self.knockT - dt
    Collision.move(room, self, self.kvx * dt, self.kvy * dt)
    return
  end
  self:think(dt, room, player)
end

function Enemy:think() end
function Enemy:drawBody() end

function Enemy:draw(ox, oy)
  local sh = self.flash > 0 and Entity.flashShader() or nil
  if sh then love.graphics.setShader(sh) end
  self:drawBody(ox or 0, oy or 0)
  if sh then love.graphics.setShader() end
end

return Enemy
