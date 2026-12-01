-- Thế giới: tra phòng theo toạ độ lưới + lưu cờ trạng thái lâu dài (rương đã mở...).
local Rooms = require("src.data.rooms")
local Room = require("src.world.room")

local World = {}
World.__index = World

function World.new()
  return setmetatable({ flags = {} }, World)
end

function World:hasRoom(rx, ry) return Rooms.grid[rx .. "," .. ry] ~= nil end

function World:load(rx, ry)
  local def = Rooms.grid[rx .. "," .. ry]
  assert(def, "không có phòng " .. rx .. "," .. ry)
  return Room.new(def, rx, ry, self)
end

function World:start() return Rooms.start.x, Rooms.start.y end

function World:getFlag(k) return self.flags[k] end
function World:setFlag(k, v) self.flags[k] = (v == nil) and true or v end

return World
