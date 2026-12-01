#!/bin/bash
# Script chạy game qua PortMaster (TrimUI Brick / Brick Pro và các máy Linux handheld khác).
# Đặt file này vào thư mục ports/, thư mục game vào ports/tutienlo/.
#
# LƯU Ý: Cần binary LÖVE 11.5 cho aarch64. Script tìm theo thứ tự:
#   1) ports/tutienlo/love/love   (bản đi kèm, kèm thư viện trong love/libs/)
#   2) lệnh "love" có sẵn trên hệ thống
# Cách lấy binary: cài một port Love2D bất kỳ từ PortMaster rồi chép thư mục love của nó sang.

XDG_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}

if [ -d "/opt/system/Tools/PortMaster/" ]; then
  controlfolder="/opt/system/Tools/PortMaster"
elif [ -d "/opt/tools/PortMaster/" ]; then
  controlfolder="/opt/tools/PortMaster"
elif [ -d "$XDG_DATA_HOME/PortMaster/" ]; then
  controlfolder="$XDG_DATA_HOME/PortMaster"
else
  controlfolder="/roms/ports/PortMaster"
fi

source $controlfolder/control.txt
[ -f "${controlfolder}/mod_${CFW_NAME}.txt" ] && source "${controlfolder}/mod_${CFW_NAME}.txt"
get_controls

GAMEDIR="/$directory/ports/tutienlo"
cd "$GAMEDIR"
> "$GAMEDIR/log.txt" && exec > >(tee "$GAMEDIR/log.txt") 2>&1

# Lưu save trong thư mục port cho dễ sao lưu
export XDG_DATA_HOME="$GAMEDIR/save"
mkdir -p "$XDG_DATA_HOME"

# Map tay cầm cho SDL (LÖVE đọc biến này)
export SDL_GAMECONTROLLERCONFIG="$sdl_controllerconfig"

if [ -x "$GAMEDIR/love/love" ]; then
  LOVE="$GAMEDIR/love/love"
  export LD_LIBRARY_PATH="$GAMEDIR/love/libs:$LD_LIBRARY_PATH"
else
  LOVE="love"
fi

# gptokeyb lo phím thoát (Start+Select); game tự đọc tay cầm qua SDL
$GPTOKEYB "love" &
pm_platform_helper "$LOVE"
"$LOVE" "$GAMEDIR/gamedata/game.love"
pm_finish
