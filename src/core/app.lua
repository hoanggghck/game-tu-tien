-- Vòng đời ứng dụng: khởi tạo hệ thống lõi rồi giao cho State.
local Screen = require("src.core.screen")
local Input  = require("src.core.input")
local State  = require("src.core.state")
local Sprite = require("src.core.sprite")
local Audio  = require("src.core.audio")
local Font   = require("src.core.font")
local Debug  = require("src.core.debug")

local App = {}

function App.load(args)
  love.graphics.setDefaultFilter("nearest", "nearest")
  Debug.init(args or {})
  Screen.init()
  Font.load()
  Sprite.load(require("src.data.sprites"))
  Audio.load()
  State.switch(require("src.states.title"))
end

function App.update(dt)
  dt = math.min(dt, 1 / 20) -- tránh "nhảy cóc" khi máy giật
  if Debug.smoke then dt = 1 / 60 end -- test tự động: bước thời gian cố định, kết quả lặp lại được
  Debug.preUpdate()
  Input.update()
  if Input.quitCombo() then love.event.quit() end
  State.update(dt)
end

function App.draw()
  Screen.begin()
  State.draw()
  Screen.finish()
  Debug.postDraw()
end

function App.resize(w, h)
  Screen.resize(w, h)
end

return App
