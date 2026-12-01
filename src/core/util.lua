local Util = {}

function Util.clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
function Util.lerp(a, b, t) return a + (b - a) * t end
function Util.sign(v) return v > 0 and 1 or (v < 0 and -1 or 0) end

function Util.overlap(ax, ay, aw, ah, bx, by, bw, bh)
  return ax < bx + bw and bx < ax + aw and ay < by + bh and by < ay + ah
end

function Util.pointIn(px, py, x, y, w, h)
  return px >= x and px < x + w and py >= y and py < y + h
end

function Util.dist(ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  return math.sqrt(dx * dx + dy * dy)
end

function Util.normalize(x, y)
  local l = math.sqrt(x * x + y * y)
  if l == 0 then return 0, 0 end
  return x / l, y / l
end

-- Hướng chữ -> vector
Util.DIR = {
  up = { 0, -1 },
  down = { 0, 1 },
  left = { -1, 0 },
  right = { 1, 0 },
}

return Util
