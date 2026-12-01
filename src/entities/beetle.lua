-- Thạch Giáp Trùng: đứng yên, khi người chơi thẳng hàng thì gồng rồi lao tới.
local Enemy = require("src.entities.enemy")
local Collision = require("src.world.collision")
local Sprite = require("src.core.sprite")

local Beetle = setmetatable({}, { __index = Enemy })
Beetle.__index = Beetle

local ALIGN, SIGHT = 9, 120
local WINDUP, CHARGE_SPEED, CHARGE_MAX, REST = 0.35, 120, 1.2, 0.8

function Beetle.new(x, y)
  local self = setmetatable({}, Beetle)
  self.hitbox = { x = 2, y = 5, w = 12, h = 9 }
  Enemy.init(self, x, y, {
    kind = "beetle", hp = 3, atk = 2, qi = 5,
    drops = { { "stone", 0.7 }, { "pill", 0.15 } },
  })
  self.state, self.stateT = "idle", 0
  self.dirX, self.dirY = 0, 1
  return self
end

function Beetle:think(dt, room, player)
  self.stateT = self.stateT - dt
  local cx, cy = self:center()
  local px, py = player:center()
  local dx, dy = px - cx, py - cy

  if self.state == "idle" then
    if math.abs(dx) < ALIGN and math.abs(dy) < SIGHT then
      self.dirX, self.dirY = 0, dy > 0 and 1 or -1
      self.state, self.stateT = "windup", WINDUP
    elseif math.abs(dy) < ALIGN and math.abs(dx) < SIGHT then
      self.dirX, self.dirY = dx > 0 and 1 or -1, 0
      self.state, self.stateT = "windup", WINDUP
    end
  elseif self.state == "windup" then
    if self.stateT <= 0 then self.state, self.stateT = "charge", CHARGE_MAX end
  elseif self.state == "charge" then
    local bx, by = Collision.move(room, self, self.dirX * CHARGE_SPEED * dt, self.dirY * CHARGE_SPEED * dt)
    if bx or by or self.stateT <= 0 then self.state, self.stateT = "rest", REST end
  elseif self.state == "rest" then
    if self.stateT <= 0 then self.state = "idle" end
  end
end

function Beetle:drawBody(ox, oy)
  local shake = (self.state == "windup") and (math.floor(self.t * 30) % 2) or 0
  local r = 0
  if self.dirX > 0 then r = math.pi / 2 elseif self.dirX < 0 then r = -math.pi / 2
  elseif self.dirY > 0 then r = math.pi end
  Sprite.draw("beetle", ox + self.x + 8 + shake, oy + self.y + 8, r, 1, 1, 8, 8)
end

return Beetle
