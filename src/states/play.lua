-- Màn chơi chính: điều phối phòng, người chơi, yêu thú, vật phẩm, chuyển phòng, hộp thoại.
local State = require("src.core.state")
local Input = require("src.core.input")
local Audio = require("src.core.audio")
local Util = require("src.core.util")
local World = require("src.world.world")
local Room = require("src.world.room")
local Player = require("src.entities.player")
local Enemies = require("src.entities.enemies")
local Pickup = require("src.entities.pickup")
local Particles = require("src.entities.particles")
local Hud = require("src.ui.hud")
local Dialog = require("src.ui.dialog")
local Strings = require("src.data.strings")

local Play = {}

local W, H = Room.COLS * Room.TILE, Room.ROWS * Room.TILE
local TRANS_TIME = 0.45

function Play:enter()
  self.world = World.new()
  self.player = Player.new()
  self.hud = Hud.new()
  self.particles = Particles.new()
  self.time = 0
  self:respawn()
  self.dialog = Dialog.new(Strings.intro)
end

-- Về phòng xuất phát, hồi đầy máu (giữ nguyên cảnh giới, linh thạch)
function Play:respawn()
  local sx, sy = self.world:start()
  self:loadRoom(sx, sy)
  local p = self.player
  p.hp = p.maxHp
  p.invuln, p.knockT, p.attackT = 0, 0, 0
  for _, s in ipairs(self.room.spawns) do
    if s.kind == "P" then p.x, p.y = s.x, s.y end
  end
end

function Play:loadRoom(rx, ry)
  self.room = self.world:load(rx, ry)
  self:spawnEnemies()
  self.hud:banner(self.room.def.name)
end

function Play:spawnEnemies()
  self.enemies, self.pickups = {}, {}
  self.particles:clear()
  for _, s in ipairs(self.room.spawns) do
    local make = Enemies[s.kind]
    if make then self.enemies[#self.enemies + 1] = make(s.x, s.y) end
  end
end

------------------------------------------------------------------ CHUYỂN PHÒNG
function Play:startTransition(dx, dy)
  local p = self.player
  local to = self.world:load(self.room.rx + dx, self.room.ry + dy)
  -- Vị trí đích trong phòng mới: dịch qua mép + bước vào thêm vài pixel
  local px1 = p.x - dx * W + dx * 6
  local py1 = p.y - dy * H + dy * 6
  self.trans = { dx = dx, dy = dy, t = 0, from = self.room, to = to, px0 = p.x, py0 = p.y, px1 = px1, py1 = py1 }
  self.enemies, self.pickups = {}, {}
  self.particles:clear()
end

function Play:updateTransition(dt)
  local tr = self.trans
  tr.t = math.min(1, tr.t + dt / TRANS_TIME)
  if tr.t >= 1 then
    self.room = tr.to
    self.player.x, self.player.y = tr.px1, tr.py1
    self.trans = nil
    self:spawnEnemies()
    self.hud:banner(self.room.def.name)
  end
end

function Play:checkExit()
  local cx, cy = self.player:center()
  if cx < 0 then self:startTransition(-1, 0)
  elseif cx >= W then self:startTransition(1, 0)
  elseif cy < 0 then self:startTransition(0, -1)
  elseif cy >= H then self:startTransition(0, 1) end
end

------------------------------------------------------------------ CHIẾN ĐẤU / TƯƠNG TÁC
function Play:dropLoot(e)
  local cx, cy = e:center()
  for _, d in ipairs(e.drops) do
    if love.math.random() < d[2] then
      self.pickups[#self.pickups + 1] = Pickup.new(d[1], cx + love.math.random(-3, 3), cy + love.math.random(-3, 3))
      return
    end
  end
end

function Play:swordHits()
  local p = self.player
  local pts = p:swordPoints()
  local px, py = p:center()

  for _, e in ipairs(self.enemies) do
    if not e.dead and not p.hitThisSwing[e] then
      local x, y, w, h = e:box()
      for _, pt in ipairs(pts) do
        if Util.pointIn(pt[1], pt[2], x - 2, y - 2, w + 4, h + 4) then
          p.hitThisSwing[e] = true
          if e:damage(p.atk, px, py) then
            local cx, cy = e:center()
            self.particles:burst(cx, cy, 14, { "w", "e", "C" }, 50, 0.5)
            self:dropLoot(e)
            if p:gainQi(e.qi) then self:onBreakthrough() end
          end
          break
        end
      end
    end
  end

  -- Chém cỏ linh
  for _, pt in ipairs(pts) do
    local tx, ty = math.floor(pt[1] / 16), math.floor(pt[2] / 16)
    local t = self.room:tileDef(tx, ty)
    if t and t.cuttable then
      self.room:set(tx, ty, t.becomes)
      Audio.play("cut")
      local cx, cy = tx * 16 + 8, ty * 16 + 8
      self.particles:burst(cx, cy, 10, { "G", "g", "D" }, 45, 0.45)
      local r = love.math.random()
      if r < 0.25 then
        self.pickups[#self.pickups + 1] = Pickup.new("stone", cx, cy)
      elseif r < 0.32 then
        self.pickups[#self.pickups + 1] = Pickup.new("pill", cx, cy)
      end
    end
  end
end

function Play:onBreakthrough()
  local p = self.player
  local r = p:realmData()
  local cx, cy = p:center()
  self.particles:rise(cx, cy, 30)
  self.hud:banner(Strings.breakthrough:format(r.name, r.stage), 2.5)
end

function Play:tryInteract()
  local p = self.player
  local tx, ty = p:facingTile()
  local t = self.room:tileDef(tx, ty)
  if not (t and t.interact) then return false end
  if t.interact == "chest" then
    local chests = self.room.def.chests or {}
    local content = chests[tx .. "," .. ty]
    self.room:set(tx, ty, "t")
    self.world:setFlag(self.room:chestKey(tx, ty))
    Audio.play("chest")
    if content and content.item == "kiem_quyet" then
      p.bonusAtk = p.bonusAtk + 1
      p:applyRealm(false)
      self.dialog = Dialog.new(Strings.chest.kiem_quyet)
    else
      self.dialog = Dialog.new(Strings.chest.empty)
    end
    return true
  end
  return false
end

function Play:collectPickups()
  local p = self.player
  local px, py, pw, ph = p:box()
  for _, it in ipairs(self.pickups) do
    if not it.dead then
      local x, y, w, h = it:box()
      if Util.overlap(px, py, pw, ph, x, y, w, h) then
        it.dead = true
        Audio.play("pickup")
        if it.kind == "stone" then
          p.stones = p.stones + 1
        elseif it.kind == "pill" then
          p:heal(2)
        end
      end
    end
  end
end

function Play:enemyContact()
  local p = self.player
  local px, py, pw, ph = p:box()
  for _, e in ipairs(self.enemies) do
    if not e.dead then
      local x, y, w, h = e:box()
      if Util.overlap(px, py, pw, ph, x, y, w, h) then
        local cx, cy = e:center()
        p:hurt(e.atk, cx, cy)
      end
    end
  end
end

local function sweep(list)
  for i = #list, 1, -1 do
    if list[i].dead then table.remove(list, i) end
  end
end

------------------------------------------------------------------ VÒNG LẶP
function Play:update(dt)
  self.time = self.time + dt
  self.hud:update(dt)

  if self.trans then return self:updateTransition(dt) end

  if self.dialog then
    self.dialog:update(dt)
    if self.dialog.done then self.dialog = nil end
    return
  end

  if Input.pressed("pause") then
    State.push(require("src.states.pause"))
    return
  end

  local p = self.player
  if Input.pressed("attack") and not p:attacking() and p.knockT <= 0 then
    if not self:tryInteract() then p:startAttack() end
  end

  p:update(dt, self.room)
  if p:attacking() then self:swordHits() end

  for _, e in ipairs(self.enemies) do e:update(dt, self.room, p) end
  for _, it in ipairs(self.pickups) do it:update(dt) end
  self.particles:update(dt)

  self:enemyContact()
  self:collectPickups()
  sweep(self.enemies)
  sweep(self.pickups)

  if p.hp <= 0 then
    State.push(require("src.states.gameover"), self)
    return
  end

  self:checkExit()
end

function Play:drawWorld(ox, oy)
  -- Sắp xếp theo y để nhân vật đứng trước/sau đúng chiều sâu
  local drawables = {}
  for _, e in ipairs(self.enemies) do drawables[#drawables + 1] = e end
  drawables[#drawables + 1] = self.player
  table.sort(drawables, function(a, b) return a.y < b.y end)

  for _, it in ipairs(self.pickups) do it:draw(ox, oy) end
  for _, d in ipairs(drawables) do d:draw(ox, oy) end
  self.particles:draw(ox, oy)
end

function Play:draw()
  if self.trans then
    local tr = self.trans
    local t = tr.t * tr.t * (3 - 2 * tr.t) -- smoothstep
    tr.from:draw(-tr.dx * W * t, -tr.dy * H * t, self.time)
    local tox, toy = tr.dx * W * (1 - t), tr.dy * H * (1 - t)
    tr.to:draw(tox, toy, self.time)
    local p = self.player
    local sx, sy = p.x, p.y
    p.x = Util.lerp(tr.px0 - tr.dx * W, tr.px1, t)
    p.y = Util.lerp(tr.py0 - tr.dy * H, tr.py1, t)
    p:draw(tox, toy)
    p.x, p.y = sx, sy
  else
    self.room:draw(0, 0, self.time)
    self:drawWorld(0, 0)
  end

  self.hud:draw(self.player)
  if self.dialog then self.dialog:draw() end
end

return Play
