-- the moment the title gives way to the story: which pictures still show the cursor?
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.till(function() return T.r(0xCB) == 0x0C end, 1500); T.log("story begins at %d", T.frame)
  for i = 1, 14 do T.shot(string.format("e%02d", i)); T.log("%d sprite %02X %02X rendering %02X", i, T.r(0x7E0), T.r(0x7E1), T.r(0x46)); T.wait(10) end end)
