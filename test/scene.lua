-- pictures of the scenes between title and first stage
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.wait(200); T.press("start", 4, 200); local n = 0
  while T.frame < 2380 do if T.frame > 2136 and T.frame < 2380 and T.frame % 40 == 0 then T.shot("s"..T.frame) end
    if T.frame % 44 < 4 then T.hold("a") else T.hold("") end; T.wait(1) end; T.shot("s2380"); T.log("cam %02X:%02X A5 %02X", T.r(0x53F), T.r(0x53E), T.r(0xA5)) end)
