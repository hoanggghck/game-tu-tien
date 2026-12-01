-- Hộp thoại chữ chạy (typewriter) ở đáy màn hình. Nhấn A: hiện hết / sang trang.
local Font = require("src.core.font")
local Input = require("src.core.input")
local Audio = require("src.core.audio")
local Palette = require("src.core.palette")
local utf8 = require("utf8")

local Dialog = {}
Dialog.__index = Dialog

local CHARS_PER_SEC = 45

function Dialog.new(pages, onClose)
  return setmetatable({ pages = pages, page = 1, shown = 0, onClose = onClose, done = false }, Dialog)
end

function Dialog:current() return self.pages[self.page] end

function Dialog:update(dt)
  local text = self:current()
  local len = utf8.len(text)
  if self.shown < len then
    local before = math.floor(self.shown)
    self.shown = math.min(len, self.shown + CHARS_PER_SEC * dt)
    if math.floor(self.shown) ~= before and before % 3 == 0 then Audio.play("blip") end
    if Input.pressed("attack") then self.shown = len end
  elseif Input.pressed("attack") then
    if self.page < #self.pages then
      self.page, self.shown = self.page + 1, 0
    else
      self.done = true
      if self.onClose then self.onClose() end
    end
  end
end

function Dialog:draw()
  local x, y, w, h = 6, 140, 244, 46
  love.graphics.setColor(Palette.k)
  love.graphics.rectangle("fill", x - 1, y - 1, w + 2, h + 2)
  love.graphics.setColor(Palette.U)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(Palette.c)
  love.graphics.rectangle("line", x + 1.5, y + 1.5, w - 3, h - 3)

  local text = self:current()
  local n = math.floor(self.shown)
  local cut = utf8.offset(text, n + 1)
  local visible = cut and text:sub(1, cut - 1) or text
  Font.shadow(visible, x + 6, y + 3, Palette.w, nil, w - 12, "left")

  -- Mũi tên "tiếp" nhấp nháy
  if self.shown >= utf8.len(text) and math.floor(love.timer.getTime() * 3) % 2 == 0 then
    love.graphics.setColor(Palette.y)
    love.graphics.polygon("fill", x + w - 12, y + h - 9, x + w - 6, y + h - 9, x + w - 9, y + h - 5)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

return Dialog
