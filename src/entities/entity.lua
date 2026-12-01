-- Phần chung cho mọi thực thể có hitbox.
local Entity = {}
Entity.__index = Entity

function Entity.init(self, x, y)
  self.x, self.y = x, y
  self.hitbox = self.hitbox or { x = 3, y = 6, w = 10, h = 9 }
  self.dead = false
  self.flash = 0
  return self
end

function Entity.box(self)
  local hb = self.hitbox
  return self.x + hb.x, self.y + hb.y, hb.w, hb.h
end

function Entity.center(self)
  local x, y, w, h = Entity.box(self)
  return x + w / 2, y + h / 2
end

-- Shader nháy trắng khi trúng đòn (chạy được trên GLES2 của Brick)
local flashShader
function Entity.flashShader()
  if flashShader == nil then
    local ok, sh = pcall(love.graphics.newShader, [[
      vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
        vec4 p = Texel(tex, tc);
        return vec4(1.0, 1.0, 1.0, p.a) * color;
      }
    ]])
    flashShader = ok and sh or false
  end
  return flashShader or nil
end

return Entity
