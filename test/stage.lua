-- STG=n: a new game, but the scene before the first stage leads to stage n ($04B8, read at $830E). Saves stage<n>.mss and a picture
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local n = tonumber(os.getenv("STG")); local go = false
  T.onexec(0x830D, function() if T.r(0x5E) == 0xF9 then T.w(0x4B8, n); go = true end end)
  T.wait(200); T.press("start", 4, 200)
  while not go do T.press("a", 4, 40) if T.frame > 4000 then error("scene not reached") end end
  if not T.till(function() return T.r(0xCB) == n and T.r(0xA0) == 0x80 and T.r(0xC1) == 0 end, 900) then T.log("stage %d not loaded: CB=%02X A0=%02X", n, T.r(0xCB), T.r(0xA0)) end
  T.wait(260); T.w(0x569, 0x64); T.log("stage %d: CB=%d camera %d,%d %s", n, T.r(0xCB), T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F), T.state()); T.shot("start")
  T.savefile(os.getenv("STATES").."/stage"..n..".mss")
end)
