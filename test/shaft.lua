-- how high does Strider get in the shaft of Kazakh, room 7,4? From the state of a playthrough
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); T.w(0x48F, 0x80)
  local function try(name, keys) local lo, hi, xs = 1e9, 0, {}; for h, n in keys:gmatch("([%a+]*):(%d+)") do for i = 1, tonumber(n) do T.hold(h); T.w(0x569, 0x64); T.wait(1); local y = T.wy(); lo = math.min(lo, y); hi = math.max(hi, y); if i % 8 == 0 then xs[#xs+1] = string.format("%d,%d", T.wx() // 1 | 0, y // 1 | 0) end end end; T.log("%s: highest %.0f lowest %.0f | %s", name, lo, hi, table.concat(xs, " ")) end
  T.hold(""); T.wait(60); T.log("stands at %.0f,%.0f", T.wx(), T.wy())
  try("jump on the spot", ":20 a:30 :40"); try("jump held left", "left:20 left+a:30 left:40"); try("from the right, running", "right:26 left:14 left+a:34 left:40"); try("again, later", "right:30 left:22 left+a:34 left:40"); try("to the right", "right:6 right+a:34 right:40"); T.shot("shaft") end)
