-- Vật phẩm rơi trên đất: linh thạch, đan dược.
local Entity = require("src.entities.entity")
local Sprite = require("src.core.sprite")

local Pickup = setmetatable({}, { __index = Entity })
Pickup.__index = Pickup

local LIFETIME = 10

-- kind: "stone" | "pill"
function Pickup.new(kind, x, y)
  local self = setmetatable({}, Pickup)
  self.hitbox = { x = 0, y = 0, w = 8, h = 8 }
  Entity.init(self, x - 4, y - 4)
  self.kind = kind
  self.life = LIFETIME
  self.t = 0
  return self
end

function Pickup:update(dt)
  self.t = self.t + dt
  self.life = self.life - dt
  if self.life <= 0 then self.dead = true end
end

function Pickup:draw(ox, oy)
  if self.life < 2 and math.floor(self.life * 10) % 2 == 0 then return end
  local bob = math.floor(math.sin(self.t * 5) * 1.5)
  love.graphics.setColor(0, 0, 0, 0.3)
  love.graphics.ellipse("fill", ox + self.x + 4, oy + self.y + 8, 3, 1.5)
  love.graphics.setColor(1, 1, 1, 1)
  Sprite.draw(self.kind, ox + self.x, oy + self.y - 2 + bob)
end

return Pickup
