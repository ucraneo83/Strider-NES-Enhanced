-- the arrow in the real game (Enhanced Plus): walks a script, pictures, direction and place; checks that it comes back after the menu and the map
local T = dofile(os.getenv("ST").."/lib.lua"); local wr = emu.memType.nesSaveRam
T.run(function() T.start("start"); if T.r(0x4FC) == 0 then T.w(0x4FC, 1) end; local last, shots = nil, 0
  local function W(a) return emu.read(a - 0x6000, wr) end
  local gone, seen = 0, 0
  local function look(n) for _ = 1, n do T.w(0x569, 0x14); T.wait(1); local d = W(0x603D); local vis = T.r(0x7F0) < 0xF0; if vis then seen = seen + 1 else gone = gone + 1 end
      if d ~= last then T.log("picture %d: direction %d, shape %d, Strider %d,%d room %d,%d", T.frame, d, W(0x603C), T.wx() // 1 | 0, T.wy() // 1 | 0, W(0x6038), W(0x6037)); last = d; if shots < 14 then shots = shots + 1; T.shot(string.format("d%02d", shots)) end end end end
  look(30); T.check(T.r(0x7F0) < 0xF0, "the arrow is there after the start"); T.shot("a-start")
  T.press("select", 4, 170); T.shot("b-menu"); T.check(T.r(0x7F0) >= 0xF0, "no arrow in the menu"); T.press("start", 4, 60); T.press("start", 4, 170); T.press("select", 4, 170); look(20); T.check(T.r(0x7F0) < 0xF0, "the arrow is back after menu and map"); T.shot("c-back")
  gone, seen = 0, 0
  for i = 1, tonumber(os.getenv("N") or 26) do T.hold(i % 4 == 3 and "right+a" or i % 7 == 5 and "right+b" or "right"); look(18); T.hold("right"); look(12) end; T.hold(""); look(20); T.shot("d-end")
  T.log("walking: arrow shown in %d pictures, missing in %d", seen, gone)
  T.w(0x48E, 0x80); look(36); T.log("file 1 held, not analysed: direction %d (255 = none)", W(0x603D)); T.check(W(0x603D) == 255, "no arrow while a file waits"); T.w(0x48F, 0x80); look(36); T.log("file 1 analysed: direction %d", W(0x603D)); T.shot("e-file2") end)
