-- Điểm vào: chỉ nối callback của LÖVE sang src/core/app.lua.
-- Không viết logic game ở đây.
local App = require("src.core.app")

function love.load(args) App.load(args) end
function love.update(dt) App.update(dt) end
function love.draw() App.draw() end
function love.resize(w, h) App.resize(w, h) end
