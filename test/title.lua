-- picture of the title, then on into the first stage: title.png, stage.png and the steps in 120 pictures
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.wait(230); T.shot("title"); T.press("start", 4, 200)
  while T.r(0xCB) ~= 0 or T.frame < 2300 do T.press("a", 4, 40) if T.frame > 6000 then error("stage not reached") end end
  T.wait(200); T.shot("stage"); local n = T.logic; T.wait(120); T.log("stage reached, %d steps in 120 pictures, %s", T.logic - n, T.state())
end)
