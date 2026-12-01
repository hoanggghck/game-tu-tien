-- Quản lý màn chơi theo dạng stack.
-- switch: thay toàn bộ; push: đè lên (vd. tạm dừng); pop: quay lại.
-- Mỗi state là table có thể có: enter(...), leave(), update(dt), draw().
local State = { stack = {} }

local function top() return State.stack[#State.stack] end

function State.switch(s, ...)
  for i = #State.stack, 1, -1 do
    local old = State.stack[i]
    if old.leave then old:leave() end
    State.stack[i] = nil
  end
  State.stack[1] = s
  if s.enter then s:enter(...) end
end

function State.push(s, ...)
  State.stack[#State.stack + 1] = s
  if s.enter then s:enter(...) end
end

function State.pop()
  local s = top()
  if s and s.leave then s:leave() end
  State.stack[#State.stack] = nil
  return s
end

function State.top() return top() end

function State.update(dt)
  local s = top()
  if s and s.update then s:update(dt) end
end

-- Vẽ từ dưới lên để state đè (pause, game over) thấy được màn phía sau
function State.draw()
  for _, s in ipairs(State.stack) do
    if s.draw then s:draw() end
  end
end

return State
