-- Hiệu ứng âm thanh tạo bằng code (chưa cần file .ogg/.wav).
-- Thay bằng file thật: Audio.sources[name] = love.audio.newSource(path, "static")
local Audio = { sources = {}, enabled = true }

local RATE = 22050

-- notes: danh sách { f0, f1, dur, wave } phát nối tiếp nhau
local function synth(notes, vol)
  local total = 0
  for _, n in ipairs(notes) do total = total + n[3] end
  local count = math.max(1, math.floor(total * RATE))
  local sd = love.sound.newSoundData(count, RATE, 16, 1)
  local i, phase = 0, 0
  for _, n in ipairs(notes) do
    local f0, f1, dur, wave = n[1], n[2], n[3], n[4] or "square"
    local len = math.floor(dur * RATE)
    for k = 0, len - 1 do
      if i >= count then break end
      local t = k / len
      local f = f0 + (f1 - f0) * t
      phase = phase + f / RATE
      local v
      if wave == "noise" then
        v = love.math.random() * 2 - 1
      elseif wave == "sine" then
        v = math.sin(phase * 2 * math.pi)
      else
        v = (phase % 1 < 0.5) and 1 or -1
      end
      local env = (1 - t) ^ 1.5
      sd:setSample(i, v * vol * env)
      i = i + 1
    end
  end
  return love.audio.newSource(sd, "static")
end

function Audio.load()
  local ok, err = pcall(function()
    Audio.sources.swing   = synth({ { 900, 300, 0.09, "noise" } }, 0.18)
    Audio.sources.hit     = synth({ { 220, 80, 0.10, "square" } }, 0.22)
    Audio.sources.cut     = synth({ { 1200, 400, 0.07, "noise" } }, 0.15)
    Audio.sources.pickup  = synth({ { 880, 880, 0.05 }, { 1320, 1320, 0.08 } }, 0.15)
    Audio.sources.hurt    = synth({ { 300, 120, 0.18, "square" } }, 0.25)
    Audio.sources.die     = synth({ { 400, 60, 0.25, "noise" } }, 0.2)
    Audio.sources.levelup = synth({
      { 523, 523, 0.08, "sine" }, { 659, 659, 0.08, "sine" },
      { 784, 784, 0.08, "sine" }, { 1047, 1047, 0.25, "sine" },
    }, 0.3)
    Audio.sources.chest   = synth({ { 392, 392, 0.1, "sine" }, { 523, 523, 0.1, "sine" }, { 784, 784, 0.3, "sine" } }, 0.3)
    Audio.sources.blip    = synth({ { 660, 660, 0.03 } }, 0.08)
  end)
  if not ok then
    Audio.enabled = false
    print("[audio] tắt âm thanh: " .. tostring(err))
  end
end

function Audio.play(name)
  if not Audio.enabled then return end
  local s = Audio.sources[name]
  if not s then return end
  s:stop()
  s:play()
end

return Audio
