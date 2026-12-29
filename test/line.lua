-- pictures over time from a start state: walk right with jumps, press A now and then (texts)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); local n, step = tonumber(os.getenv("N") or 1600), tonumber(os.getenv("STEP") or 200)
  for i = 1, n do T.w(0x569, 0x64); T.hold(i % 60 < 6 and "right+a" or "right"); T.wait(1); if i % step == 0 then T.shot(string.format("t%04d", i)); T.log("%d: CB=%d A0=%02X 0500=%02X cam %d,%d A5 %d", i, T.r(0xCB), T.r(0xA0), T.r(0x500), T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F), T.r(0xA5)) end end end)
