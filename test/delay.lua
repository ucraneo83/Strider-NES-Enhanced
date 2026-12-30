-- pictures from pressing B to the sword's first step and to the picture of it, at many moments
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(); T.wait(60); local c = {}
  for i = 1, 40 do T.wait(20 + i % 7); T.hold("b"); local n = 0; repeat T.wait(1); n = n + 1 until T.r(0x542) ~= 0 or n > 20; T.hold(""); c[n] = (c[n] or 0) + 1 end
  local s = ""; for n, k in pairs(c) do s = s..string.format(" %d pictures: %d times;", n, k) end; T.log("sword begins after%s", s) end)
