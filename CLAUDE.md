# Hướng dẫn cho AI agent

Dự án: game Love2D (LÖVE 11.5, Lua 5.1/LuaJIT) chạy trên TrimUI Brick (máy yếu: Allwinner A133P, 1GB RAM, GPU PowerVR GLES2).
Đọc `docs/ARCHITECTURE.md` trước khi sửa.

## Quy tắc

- Mỗi file là một module `local M = {} ... return M`. Không dùng biến global.
- `require` theo đường dẫn chấm từ gốc: `require("src.core.input")`.
- Nội dung game (bản đồ, chỉ số, chữ, pixel art) nằm trong `src/data/`. Không hardcode chữ hiển thị trong logic, đưa vào `src/data/strings.lua`.
- Code game chỉ đọc input qua `Input.down/pressed/axis` với tên action, không gọi `love.keyboard` trực tiếp.
- Mọi thứ vẽ ở hệ toạ độ ảo 256×192. Không vẽ trực tiếp ra màn hình thật.
- Làm tròn toạ độ khi vẽ sprite (`Sprite.draw` đã làm) để pixel không nhoè.
- Hiệu năng: tránh tạo table/closure mới mỗi frame trong vòng lặp lớn, tránh shader nặng, không dùng texture lớn.
- Comment và chữ trong game viết tiếng Việt.

## Thêm nội dung thường gặp

- **Sprite mới**: thêm mảng chuỗi vào `src/data/sprites.lua`, mọi hàng phải cùng độ dài, ký tự lấy trong `src/core/palette.lua`.
- **Ô bản đồ mới**: thêm vào `src/data/tiles.lua` với một ký tự chưa dùng.
- **Phòng mới**: `add(x, y, {...})` trong `src/data/rooms.lua`, 12 hàng × 16 ký tự, chừa lối đi ở mép trùng với phòng kề bên.
- **Yêu thú mới**: tạo `src/entities/<ten>.lua` kế thừa `Enemy` (xem `slime.lua`), đăng ký ký tự spawn trong `src/entities/enemies.lua`, thêm ký tự đó vào bảng `SPAWN` trong `src/world/room.lua`.

## Kiểm tra trước khi xong việc

```bash
for f in $(find . -name '*.lua'); do luac5.1 -p "$f"; done   # cú pháp
xvfb-run -a love . --smoke                                  # phải in "SMOKE OK"
xvfb-run -a love . --smoke --shots                          # xem ảnh để soát giao diện
```
Khi đổi bản đồ hoặc luồng màn chơi, cập nhật kịch bản trong `src/core/debug.lua` để smoke test vẫn đi qua được.
