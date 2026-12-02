#!/usr/bin/env bash
# Đóng gói game (chạy trên Linux/macOS/Git Bash).
#   build/game.love                      -> chạy được bằng: love build/game.love
#   build/portmaster/ports/...           -> chép thẳng vào thư mục ports/ trên thẻ nhớ máy
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf build
mkdir -p build

# assets/design holds HTML design previews, not game data: keep them out of the package
zip -9 -q -r build/game.love main.lua conf.lua src assets -x "assets/design/*"
echo "✓ build/game.love"

PORT=build/portmaster/ports
mkdir -p "$PORT/tutienlo/gamedata"
cp build/game.love "$PORT/tutienlo/gamedata/"
cp "port/Tu Tien Lo.sh" "$PORT/"
cp port/port.json "$PORT/tutienlo/"
chmod +x "$PORT/Tu Tien Lo.sh"
echo "✓ $PORT (chép nội dung thư mục này vào ports/ trên thẻ nhớ)"
