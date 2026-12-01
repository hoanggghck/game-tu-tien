# Kiến trúc

```
main.lua, conf.lua        Điểm vào LÖVE (không chứa logic game)
src/
  core/                   Hạ tầng, không biết gì về luật chơi
    app.lua               Khởi tạo, vòng update/draw
    screen.lua            Canvas ảo 256x192, scale nguyên lần
    input.lua             Gộp phím + tay cầm thành action (up, attack, pause...)
    state.lua             Stack màn chơi: switch / push / pop
    sprite.lua            Dựng ảnh từ pixel text, cache theo tên
    palette.lua           Bảng màu ký tự -> RGB
    font.lua, audio.lua   Font VT323, âm thanh tổng hợp bằng code
    util.lua              Hàm toán học, va chạm hộp
    debug.lua             Chế độ --smoke (test tự động)
  data/                   DỮ LIỆU THUẦN: sửa nội dung game ở đây
    sprites.lua           Pixel art
    tiles.lua             Định nghĩa ô bản đồ
    rooms.lua             Bản đồ các phòng + vị trí spawn + nội dung rương
    realms.lua            Cảnh giới tu luyện (linh khí cần, máu, công)
    strings.lua           Toàn bộ chữ hiển thị
  world/                  Phòng, thế giới, va chạm với lưới ô
  entities/               Người chơi, yêu thú, vật phẩm, hạt hiệu ứng
  ui/                     HUD, hộp thoại
  states/                 title, play, pause, gameover
assets/fonts/             Font + giấy phép
port/                     Script + metadata PortMaster
tools/                    Script đóng gói
```

## Luồng chính

`main.lua` → `core/app.lua` → `State` (title → play; pause/gameover là state **đè** lên play).

`states/play.lua` điều phối mỗi frame:
1. Đang chuyển phòng → chỉ chạy hiệu ứng trượt màn
2. Đang có hội thoại → chỉ cập nhật hội thoại
3. Còn lại: input → player → kiếm trúng địch/cỏ → yêu thú → vật phẩm → va chạm → kiểm tra ra mép phòng

## Toạ độ và đơn vị

- 1 ô = 16 px, 1 phòng = 16×12 ô = đúng 1 màn hình 256×192
- Entity: `x, y` = góc trên-trái sprite 16×16; `hitbox = {x, y, w, h}` là offset tính từ đó
- Lưới phòng trong `rooms.lua` dùng toạ độ `x,y` (phải là +x, xuống là +y)

## Hướng mở rộng gợi ý

- Lưu game (`love.filesystem.write` + serialize player + world.flags)
- Kỹ năng tu tiên gắn vào action `skill` (kiếm khí bắn xa, độn thổ...), tiêu hao linh khí
- NPC + cửa hàng dùng linh thạch
- Boss cuối khu vực, chìa khoá / cửa phong ấn
- Thay sprite text bằng PNG: `Sprite.loadFile(name, path)` — code còn lại không đổi
- Nhạc nền: thêm file .ogg vào `assets/` và `love.audio.newSource(path, "stream")`
