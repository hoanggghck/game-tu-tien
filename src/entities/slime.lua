-- Thủy Nê Yêu: đi lang thang, thấy người trong tầm thì bò tới.
local Enemy = require("src.entities.enemy")
local Collision = require("src.world.collision")
local Sprite = require("src.core.sprite")
local Util = require("src.core.util")

local Slime = setmetatable({}, { __index = Enemy })
Slime.__index = Slime

local WANDER_SPEED, CHASE_SPEED, SIGHT = 20, 30, 60

function Slime.new(x, y)
  local self = setmetatable({}, Slime)
  self.hitbox = { x = 3, y = 6, w = 10, h = 8 }
  Enemy.init(self, x, y, {
    kind = "slime", hp = 2, atk = 1, qi = 3,
    drops = { { "stone", 0.5 }, { "pill", 0.12 } },
  })
  self.dirX, self.dirY, self.turnT = 0, 0, 0
  return self
end

function Slime:think(dt, room, player)
  local cx, cy = self:center()
  local px, py = player:center()
  local speed = WANDER_SPEED
  if Util.dist(cx, cy, px, py) < SIGHT then
    self.dirX, self.dirY = Util.normalize(px - cx, py - cy)
    speed = CHASE_SPEED
  else
    self.turnT = self.turnT - dt
    if self.turnT <= 0 then
      self.turnT = 1 + love.math.random() * 1.5
      local dirs = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 0, 0 } }
      local d = dirs[love.math.random(#dirs)]
      self.dirX, self.dirY = d[1], d[2]
    end
  end
  -- Slime di chuyển theo nhịp "nhún"
  local hop = math.max(0, math.sin(self.t * 6))
  local bx, by = Collision.move(room, self, self.dirX * speed * hop * dt * 1.6, self.dirY * speed * hop * dt * 1.6)
  if bx then self.dirX = -self.dirX end
  if by then self.dirY = -self.dirY end
end

function Slime:drawBody(ox, oy)
  local squash = 1 + math.sin(self.t * 6) * 0.12
  -- Neo ở đáy sprite để nhún không bị trôi
  Sprite.draw("slime", ox + self.x + 8, oy + self.y + 14, 0, 1 / squash, squash, 8, 14)
end

return Slime
