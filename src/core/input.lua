-- Gộp bàn phím + tay cầm thành "hành động" (action).
-- Code game chỉ hỏi Input.pressed("attack"), không hỏi phím cụ thể.
local Input = {}

-- Trên Brick: SDL map nút theo vị trí kiểu Xbox, nên nhận cả a/b cho tấn công
-- để người chơi không phải nhớ layout Nintendo hay Xbox.
local bindings = {
  up     = { keys = { "up", "w" },            pad = { "dpup" },    axis = { "lefty", -1 } },
  down   = { keys = { "down", "s" },          pad = { "dpdown" },  axis = { "lefty", 1 } },
  left   = { keys = { "left", "a" },          pad = { "dpleft" },  axis = { "leftx", -1 } },
  right  = { keys = { "right", "d" },         pad = { "dpright" }, axis = { "leftx", 1 } },
  attack = { keys = { "z", "j", "space" },    pad = { "a", "b" } },
  skill  = { keys = { "x", "k" },             pad = { "x", "y" } },
  pause  = { keys = { "return", "escape" },   pad = { "start" } },
  select = { keys = { "tab" },                pad = { "back" } },
}

local DEADZONE = 0.45
local down, prev, virtual = {}, {}, {}

local function padDown(button)
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isGamepad() and j:isGamepadDown(button) then return true end
  end
  return false
end

local function axisDown(axis, sign)
  for _, j in ipairs(love.joystick.getJoysticks()) do
    if j:isGamepad() and j:getGamepadAxis(axis) * sign > DEADZONE then return true end
  end
  return false
end

function Input.update()
  for name, b in pairs(bindings) do
    prev[name] = down[name] or false
    local d = virtual[name] or false
    if not d then
      for _, k in ipairs(b.keys) do
        if love.keyboard.isDown(k) then d = true break end
      end
    end
    if not d and b.pad then
      for _, p in ipairs(b.pad) do
        if padDown(p) then d = true break end
      end
    end
    if not d and b.axis then d = axisDown(b.axis[1], b.axis[2]) end
    down[name] = d
  end
end

function Input.down(action) return down[action] == true end
function Input.pressed(action) return down[action] == true and not prev[action] end

-- Trả về hướng di chuyển (-1/0/1, -1/0/1)
function Input.axis()
  local x, y = 0, 0
  if down.left then x = x - 1 end
  if down.right then x = x + 1 end
  if down.up then y = y - 1 end
  if down.down then y = y + 1 end
  return x, y
end

-- Dùng cho chế độ test tự động (src/core/debug.lua)
function Input.setVirtual(action, value) virtual[action] = value or nil end

-- Start + Select cùng lúc = thoát game (chuẩn trên máy handheld)
function Input.quitCombo() return down.pause and down.select end

return Input
