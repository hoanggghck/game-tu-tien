-- Định nghĩa ô bản đồ. Ký tự dùng trong src/data/rooms.lua.
--   base     : sprite nền
--   over     : sprite vẽ đè (cây, đá, bụi...)
--   solid    : chặn di chuyển
--   cuttable : chém được bằng kiếm -> biến thành ô "becomes"
--   animated : danh sách sprite luân phiên (vẽ mỗi frame, không bake)
--   interact : tên hành động khi nhấn A trước mặt (xử lý trong states/play.lua)
return {
  ["."] = { name = "grass", base = "grass" },
  [","] = { name = "flower", base = "grass", over = "flower" },
  ["="] = { name = "path", base = "path" },
  ["#"] = { name = "tree", base = "grass", over = "tree", solid = true },
  ["b"] = { name = "bush", base = "grass", over = "bush", solid = true, cuttable = true, becomes = "." },
  ["o"] = { name = "rock", base = "grass", over = "rock", solid = true },
  ["~"] = { name = "water", animated = { "water", "water_2" }, solid = true },
  ["T"] = { name = "chest", base = "path", over = "chest", solid = true, interact = "chest" },
  ["t"] = { name = "chest_open", base = "path", over = "chest_open", solid = true },
}
