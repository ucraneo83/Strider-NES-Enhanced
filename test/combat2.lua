-- second B press during a swing; swings under a low roof; camera while jumping, walking and turning
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local base = T.mark(); local swings, tests, last = 0, 0, 0
  T.onexec(0xC15E, function() local s = T.r(0x542); if T.r(0x550) + T.r(0x551) > 0 then tests = tests + 1 end; if s == 1 and last ~= 1 then swings = swings + 1 end last = s end)
  local row = ""
  for k = 3, 14 do T.back(base); T.place(60, 911, 1, nil, 191); T.wait(6); swings = 0
    T.hold("b"); T.wait(2); T.hold(""); T.wait(k - 2); T.hold("b"); T.wait(2); T.hold(""); T.wait(16); row = row .. " " .. swings end
  T.log("swings from two presses 3..14 frames apart:%s", row)
  local rx, ry = tonumber(os.getenv("RX")), tonumber(os.getenv("RY"))
  T.back(base); T.place(rx, ry, 1); T.wait(10); T.hold("down"); T.wait(10); T.hold(""); T.wait(10); local roof = T.r(0x37B); tests = 0; T.hold("b"); T.wait(2); T.hold(""); T.wait(6); T.shot("roof"); T.wait(8)
  T.log("under a low roof (flag %d, at %.0f,%.0f): sword point present in %d frames", roof, T.wx(), T.wy(), tests)
  T.back(base); T.place(60, 911, 1, nil, 191); T.wait(10); tests = 0; T.hold("b"); T.wait(2); T.hold(""); T.wait(14); T.log("standing: sword point present in %d frames", tests)
  -- camera
  local function cam() return T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F) end
  T.back(base); T.place(100, 911, 1, nil, 191); T.wait(10); local _, y0 = cam(); local lo, moves, ly = y0, 0, y0
  T.hold("a"); T.wait(3); T.hold(""); for f = 1, 55 do T.wait(1); local _, y = cam(); lo = math.min(lo, y); if y ~= ly then moves = moves + 1 end ly = y end
  T.log("one jump on the floor: camera moves up %d px, in %d frames, ends %+d", y0 - lo, moves, ly - y0)
  T.back(base); T.place(260, 911, 1, nil, 191); T.wait(6); T.hold("right"); T.wait(70); local sx = T.r(0x508); local c0 = cam(); T.shot("right")
  T.hold("left"); local n = 0; while cam() >= c0 and n < 60 do T.wait(1); n = n + 1 end
  T.wait(20); T.log("walking right he is at screen x %d (%d px visible ahead); after turning the camera follows after %d frames; walking left at x %d (%d px ahead)", sx, 256 - sx, n, T.r(0x508), T.r(0x508))
end)
