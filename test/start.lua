-- title -> briefing -> first stage; saves build/s/start.mss
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.wait(200); T.press("start", 4, 200)
  while T.r(0xCB) ~= 0 or T.frame < 2300 do T.press("a", 4, 40) if T.frame > 4000 then error("stage not reached") end end
  T.wait(200); T.log("%s", T.state()); T.shot("start")
  T.savefile(os.getenv("STATES").."/start.mss")
end)
