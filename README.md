# Tu Tiên Lộ

Game hành động phiêu lưu 2D pixel, góc nhìn từ trên xuống, chủ đề tu tiên.
Viết bằng [LÖVE 11.5](https://love2d.org) (Lua), nhắm máy **TrimUI Brick / Brick Pro** (Linux, màn 1024×768) qua PortMaster. Game cũng chạy được trên Windows/macOS/Linux.

- Màn hình ảo 256×192 (4:3), phóng ×4 vừa khít màn Brick
- Toàn bộ pixel art viết dạng text trong `src/data/sprites.lua`, không cần file ảnh
- Font VT323 (OFL) hỗ trợ đầy đủ tiếng Việt

## Chạy thử trên máy tính

1. Cài LÖVE 11.5: https://github.com/love2d/love/releases/tag/11.5
2. Trong thư mục dự án chạy:
   ```bash
   love .
   ```
   Trên Windows, nếu `love` chưa có trong PATH: `"C:\Program Files\LOVE\love.exe" .`

### Điều khiển

| Hành động | Bàn phím | Tay cầm |
|---|---|---|
| Di chuyển | Mũi tên / WASD | D-pad / cần trái |
| Chém / tương tác / qua hội thoại | Z, J, Space | A hoặc B |
| Kỹ năng (để dành) | X, K | X hoặc Y |
| Tạm dừng | Enter, Esc | Start |
| Thoát | Enter + Tab | Start + Select |

## Test tự động

```bash
love . --smoke           # chạy kịch bản bấm nút, in "SMOKE OK" nếu không lỗi
love . --smoke --shots   # thêm ảnh chụp màn hình vào thư mục save của LÖVE
```
Trên Linux không có màn hình: `xvfb-run -a love . --smoke`

## Đóng gói cho TrimUI Brick (PortMaster)

```bash
./tools/build.sh                                         # Linux / macOS / Git Bash
powershell -ExecutionPolicy Bypass -File tools/build.ps1 # Windows
```
Kết quả nằm ở `build/portmaster/ports/`. Chép **nội dung** thư mục đó vào `ports/` trên thẻ nhớ (firmware cần có PortMaster, ví dụ CrossMix, NextUI, KNULLI).

> ⚠️ Cần binary LÖVE 11.5 bản aarch64 trên máy. Cách đơn giản nhất: dùng PortMaster cài một game Love2D bất kỳ, sau đó chép thư mục `love/` (binary + `libs/`) của port đó vào `ports/tutienlo/love/`. Xem chú thích trong `port/Tu Tien Lo.sh`. Bước này **chưa được thử trên máy thật**.

## Cấu trúc

Xem [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Giấy phép tài nguyên

- Font VT323: SIL Open Font License, xem `assets/fonts/OFL-VT323.txt`
