-- the title left alone: pictures until the title is back
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() for i = 1, 24 do T.wait(150); T.shot(string.format("d%02d", i)) end end)
