-- Một phòng đang được chơi: bản sao có thể sửa của bản đồ (chém cỏ, mở rương...).
-- Lớp tĩnh được "bake" vào canvas một lần để tiết kiệm draw call trên máy yếu.
local Tiles = require("src.data.tiles")
local Sprite = require("src.core.sprite")

local Room = {}
Room.__index = Room

Room.COLS, Room.ROWS, Room.TILE = 16, 12, 16
local SPAWN = { P = true, s = true, c = true }

function Room.new(def, rx, ry, world)
  local self = setmetatable({
    def = def, rx = rx, ry = ry, world = world,
    tiles = {}, spawns = {}, animated = {}, dirty = true,
  }, Room)

  assert(#def.map == Room.ROWS, ("phòng %s: cần %d hàng"):format(def.id, Room.ROWS))
  for y = 1, Room.ROWS do
    local row = def.map[y]
    assert(#row == Room.COLS, ("phòng %s hàng %d: dài %d, cần %d"):format(def.id, y, #row, Room.COLS))
    self.tiles[y] = {}
    for x = 1, Room.COLS do
      local ch = row:sub(x, x)
      if SPAWN[ch] then
        self.spawns[#self.spawns + 1] = { kind = ch, x = (x - 1) * Room.TILE, y = (y - 1) * Room.TILE }
        ch = "."
      end
      assert(Tiles[ch], ("phòng %s: ký tự ô lạ '%s'"):format(def.id, ch))
      -- Rương đã mở từ trước (lưu trong world.flags)
      if ch == "T" and world:getFlag(self:chestKey(x - 1, y - 1)) then ch = "t" end
      self.tiles[y][x] = ch
    end
  end
  return self
end

function Room:chestKey(tx, ty) return self.def.id .. ":chest:" .. tx .. "," .. ty end

function Room:get(tx, ty)
  if tx < 0 or ty < 0 or tx >= Room.COLS or ty >= Room.ROWS then return nil end
  return self.tiles[ty + 1][tx + 1]
end

function Room:tileDef(tx, ty)
  local ch = self:get(tx, ty)
  return ch and Tiles[ch] or nil
end

function Room:set(tx, ty, ch)
  self.tiles[ty + 1][tx + 1] = ch
  self.dirty = true
end

-- Ô ngoài biên: chặn, trừ khi là người chơi và có phòng kế bên theo hướng đó.
function Room:isSolid(tx, ty, ent)
  local ch = self:get(tx, ty)
  if ch == nil then
    if ent and ent.isPlayer then
      local dx = tx < 0 and -1 or (tx >= Room.COLS and 1 or 0)
      local dy = ty < 0 and -1 or (ty >= Room.ROWS and 1 or 0)
      return not self.world:hasRoom(self.rx + dx, self.ry + dy)
    end
    return true
  end
  return Tiles[ch].solid == true
end

function Room:bake()
  local T = Room.TILE
  if not self.canvas then
    self.canvas = love.graphics.newCanvas(Room.COLS * T, Room.ROWS * T)
    self.canvas:setFilter("nearest", "nearest")
  end
  self.animated = {}
  local prevCanvas = love.graphics.getCanvas()
  love.graphics.push("all")
  love.graphics.setCanvas(self.canvas)
  love.graphics.clear(0, 0, 0, 0)
  love.graphics.origin()
  love.graphics.setColor(1, 1, 1, 1)
  for y = 1, Room.ROWS do
    for x = 1, Room.COLS do
      local t = Tiles[self.tiles[y][x]]
      local px, py = (x - 1) * T, (y - 1) * T
      if t.animated then
        self.animated[#self.animated + 1] = { px, py, t.animated }
      else
        if t.base then Sprite.draw(t.base, px, py) end
        if t.over then Sprite.draw(t.over, px, py) end
      end
    end
  end
  love.graphics.pop()
  love.graphics.setCanvas(prevCanvas)
  self.dirty = false
end

function Room:draw(ox, oy, time)
  if self.dirty then self:bake() end
  ox, oy = math.floor(ox + 0.5), math.floor(oy + 0.5) -- cùng cách làm tròn với Sprite.draw
  love.graphics.setColor(1, 1, 1, 1)
  love.graphics.draw(self.canvas, ox, oy)
  local frame = math.floor((time or 0) * 2) % 2 + 1
  for _, a in ipairs(self.animated) do
    local frames = a[3]
    Sprite.draw(frames[(frame - 1) % #frames + 1], ox + a[1], oy + a[2])
  end
end

return Room
