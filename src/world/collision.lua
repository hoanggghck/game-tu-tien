-- Va chạm hộp (AABB) với lưới ô. Di chuyển tách trục X rồi Y.
-- Mỗi entity có: x, y (góc trên-trái sprite) và hitbox = { x, y, w, h } (offset).
local T = 16
local Collision = {}

function Collision.solidAt(room, x, y, w, h, ent)
  local x1, x2 = math.floor(x / T), math.floor((x + w - 0.001) / T)
  local y1, y2 = math.floor(y / T), math.floor((y + h - 0.001) / T)
  for ty = y1, y2 do
    for tx = x1, x2 do
      if room:isSolid(tx, ty, ent) then return true end
    end
  end
  return false
end

local function blocked(room, e, nx, ny)
  local hb = e.hitbox
  return Collision.solidAt(room, nx + hb.x, ny + hb.y, hb.w, hb.h, e)
end

-- Đi từng pixel tới sát vật cản
local function slide(room, e, axis, d)
  local step = d > 0 and 1 or -1
  local moved = 0
  while math.abs(moved + step) <= math.abs(d) do
    local nx = axis == "x" and e.x + moved + step or e.x
    local ny = axis == "y" and e.y + moved + step or e.y
    if blocked(room, e, nx, ny) then break end
    moved = moved + step
  end
  if axis == "x" then e.x = e.x + moved else e.y = e.y + moved end
end

-- nudge: số pixel tối đa tự trượt quanh góc (cảm giác mượt như game GBA)
-- Trả về: bị chặn trục X?, bị chặn trục Y?
function Collision.move(room, e, dx, dy, nudge)
  local bx, by = false, false
  if dx ~= 0 then
    if blocked(room, e, e.x + dx, e.y) then
      slide(room, e, "x", dx)
      bx = true
      if nudge and dy == 0 then
        for k = 1, nudge do
          for _, s in ipairs({ -k, k }) do
            if not blocked(room, e, e.x + dx, e.y + s) and not blocked(room, e, e.x, e.y + s) then
              e.y = e.y + (s > 0 and 1 or -1) * math.min(1, math.abs(dx))
              return bx, by
            end
          end
        end
      end
    else
      e.x = e.x + dx
    end
  end
  if dy ~= 0 then
    if blocked(room, e, e.x, e.y + dy) then
      slide(room, e, "y", dy)
      by = true
      if nudge and dx == 0 then
        for k = 1, nudge do
          for _, s in ipairs({ -k, k }) do
            if not blocked(room, e, e.x + s, e.y + dy) and not blocked(room, e, e.x + s, e.y) then
              e.x = e.x + (s > 0 and 1 or -1) * math.min(1, math.abs(dy))
              return bx, by
            end
          end
        end
      end
    else
      e.y = e.y + dy
    end
  end
  return bx, by
end

return Collision
