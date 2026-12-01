-- Menu tạm dừng: đè lên màn chơi, hiện thông tin tu luyện.
local State = require("src.core.state")
local Input = require("src.core.input")
local Font = require("src.core.font")
local Palette = require("src.core.palette")
local Strings = require("src.data.strings")

local Pause = {}

function Pause:enter()
  self.play = State.stack[#State.stack - 1]
end

function Pause:update()
  if Input.pressed("pause") then State.pop() end
end

function Pause:draw()
  love.graphics.setColor(0.1, 0.11, 0.17, 0.75)
  love.graphics.rectangle("fill", 0, 0, 256, 192)
  Font.shadow(Strings.paused, 0, 40, Palette.y, Font.big, 256, "center")

  local p = self.play and self.play.player
  if p then
    local r = p:realmData()
    local need = r.qi == math.huge and "∞" or tostring(r.qi)
    local lines = {
      "Cảnh giới: " .. r.name .. " · " .. r.stage,
      ("Linh khí: %d / %s"):format(p.qi, need),
      ("Sinh lực: %d / %d     Công: %d"):format(p.hp, p.maxHp, p.atk),
      ("Linh thạch: %d"):format(p.stones),
    }
    for i, l in ipairs(lines) do
      Font.shadow(l, 40, 78 + (i - 1) * 14, Palette.w)
    end
  end
  Font.shadow(Strings.resume, 0, 166, Palette.e, nil, 256, "center")
end

return Pause
