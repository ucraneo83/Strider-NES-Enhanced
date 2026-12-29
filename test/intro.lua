-- pictures from switching on: title by itself, password screen, briefing, scene, stage
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() local function at(n) while T.frame < n do T.wait(1) end end
  for _, f in ipairs{100, 200, 400, 700} do at(f); T.shot("i"..f) end
  T.press("down", 4, 40); T.press("start", 4, 120); T.shot("i800password"); T.press("b", 4, 60); T.shot("i850back"); T.press("select", 4, 60); T.press("up", 4, 40); T.press("start", 4, 200); T.shot("i900start")
  for i = 1, 14 do for _ = 1, 3 do T.press("a", 4, 40) end; T.shot(string.format("j%02d", i)) end end)
