-- Cấu hình LÖVE. Nhắm LÖVE 11.5 (bản PortMaster khuyến nghị).
function love.conf(t)
  t.identity = "game-tu-tien"      -- tên thư mục save
  t.version = "11.5"
  t.console = false

  t.window.title = "Tu Tiên Lộ"
  t.window.width = 1024            -- độ phân giải màn TrimUI Brick / Brick Pro (4:3)
  t.window.height = 768
  t.window.resizable = true
  t.window.vsync = 1
  t.window.minwidth = 256
  t.window.minheight = 192

  -- Tắt module không dùng để khởi động nhanh hơn trên máy yếu
  t.modules.physics = false
  t.modules.video = false
  t.modules.touch = false
end
