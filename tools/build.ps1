# Đóng gói game trên Windows (PowerShell).
#   powershell -ExecutionPolicy Bypass -File tools/build.ps1
# Dùng .NET ZipFile và tự ghi đường dẫn bằng "/" vì Compress-Archive (PowerShell 5)
# ghi "\" khiến LÖVE không đọc được file trong thư mục con.
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $root

if (Test-Path build) { Remove-Item build -Recurse -Force }
New-Item -ItemType Directory build | Out-Null

$lovePath = Join-Path $root "build/game.love"
$zip = [System.IO.Compression.ZipFile]::Open($lovePath, "Create")
try {
  # assets/design holds HTML design previews, not game data: keep them out of the package
  $items = @("main.lua", "conf.lua") + (Get-ChildItem -Recurse -File src, assets | Where-Object { $_.FullName -notmatch '[\\/]assets[\\/]design[\\/]' } | ForEach-Object { $_.FullName })
  foreach ($item in $items) {
    $full = (Resolve-Path $item).Path
    $rel = $full.Substring($root.Path.Length + 1).Replace("\", "/")
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $full, $rel, "Optimal") | Out-Null
  }
} finally {
  $zip.Dispose()
}
Write-Host "OK build/game.love"

$port = "build/portmaster/ports"
New-Item -ItemType Directory "$port/tutienlo/gamedata" -Force | Out-Null
Copy-Item $lovePath "$port/tutienlo/gamedata/"
Copy-Item "port/Tu Tien Lo.sh" "$port/"
Copy-Item "port/port.json" "$port/tutienlo/"
Write-Host "OK $port  (chep noi dung thu muc nay vao ports/ tren the nho)"
