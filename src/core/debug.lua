-- Chế độ chạy thử tự động (smoke test), dùng cho dev/agent/CI:
--   love . --smoke            chạy kịch bản bấm nút, không lỗi thì in "SMOKE OK" và thoát (mã 0)
--   love . --smoke --shots    như trên + chụp ảnh màn hình vào thư mục save
-- Lỗi Lua trong chế độ smoke sẽ in ra và thoát mã 1 (không treo màn lỗi xanh).
local Input = require("src.core.input")

local Debug = { smoke = false, shots = false, frame = 0 }

-- { frame bắt đầu, frame kết thúc, action }
local SCRIPT = {
  { 10, 11, "attack" },   -- màn tiêu đề -> vào game
}
-- Bấm A liên tục để qua 3 trang hội thoại mở đầu
for f = 25, 85, 10 do SCRIPT[#SCRIPT + 1] = { f, f + 1, "attack" } end
local more = {
  { 95, 115, "right" },   -- tiến về phía yêu thú
  { 118, 119, "attack" },
  { 135, 136, "attack" },
  { 152, 153, "attack" },
  { 170, 171, "pause" },  -- mở menu tạm dừng
  { 190, 191, "pause" },  -- đóng
  { 200, 430, "right" },  -- vừa đi sang phải vừa chém, rồi sang phòng bên cạnh
}
for _, s in ipairs(more) do SCRIPT[#SCRIPT + 1] = s end
for f = 205, 285, 16 do SCRIPT[#SCRIPT + 1] = { f, f + 1, "attack" } end

local SHOT_FRAMES = { [5] = "title", [122] = "combat", [180] = "pause", [250] = "fight", [405] = "transition", [460] = "room2" }
local END_FRAME = 480

function Debug.init(args)
  for _, a in ipairs(args) do
    if a == "--smoke" then Debug.smoke = true end
    if a == "--shots" then Debug.shots = true end
  end
  if Debug.smoke then
    love.errorhandler = function(msg)
      print("SMOKE FAIL: " .. tostring(msg))
      print(debug.traceback())
      os.exit(1)
    end
  end
end

function Debug.preUpdate()
  if not Debug.smoke then return end
  Debug.frame = Debug.frame + 1
  local active = {}
  for _, s in ipairs(SCRIPT) do
    if Debug.frame >= s[1] and Debug.frame <= s[2] then active[s[3]] = true end
  end
  for _, a in ipairs({ "up", "down", "left", "right", "attack", "skill", "pause", "select" }) do
    Input.setVirtual(a, active[a])
  end
  if Debug.frame >= END_FRAME then
    print("SMOKE OK")
    love.event.quit(0)
  end
end

function Debug.postDraw()
  if not (Debug.smoke and Debug.shots) then return end
  local name = SHOT_FRAMES[Debug.frame]
  if name then
    love.graphics.captureScreenshot("shot_" .. name .. ".png")
    print("SHOT " .. love.filesystem.getSaveDirectory() .. "/shot_" .. name .. ".png")
  end
end

return Debug
