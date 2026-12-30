-- walk right from the start until enemies come close; saves a state for each new kind met (enemy1.mss, ...)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local looks, n, kinds, k = {}, 0, {}, 0
  T.onexec(0xE9E1, function() local s = T.r(0xF1); looks[s] = (looks[s] or 0) + 1 end)
  T.hold("right"); local jump = 0
  for f = 1, 900 do
    if f % 45 == 10 then T.hold("right+a") elseif f % 45 == 16 then T.hold("right") end
    T.wait(1); T.w(0x569, 0x64)
    for s = 0, 0xC0, 0x40 do if T.r(0x200 + s) & 0x80 ~= 0 and (looks[s] or 0) > 0 then
      local ex = T.r(0x208+s) + 256 * T.r(0x209+s); local d = ex - T.wx(); local dy = T.r(0x20B+s) + 240 * T.r(0x20C+s) - T.wy()
      if not GUNNER and math.abs(T.r(0x20B+s) + 240 * T.r(0x20C+s) - 911) < 6 and T.r(0x21A+s) & 7 == 0 and ex > 960 and math.abs(d) < 110 then
        GUNNER = true; T.savefile(os.getenv("STATES").."/gunner.mss"); T.shot("gunner"); T.log("gunner at %+.0f, frame %d", d, f) end local id = string.format("%02X", T.r(0x202+s))
      if d > 20 and d < 90 and math.abs(dy) < 40 and not kinds[id] and T.r(0x54C) & 3 == 3 then kinds[id] = true; k = k + 1
        T.savefile(os.getenv("STATES").."/enemy"..k..".mss"); T.shot("k"..k)
        T.log("enemy%d kind %s class %d slot %02X at %+.0f,%+.0f frame %d looks %d x %.0f", k, id, T.r(0x21A+s) & 7, s, d, (T.r(0x20B+s) + 240 * T.r(0x20C+s)) - T.wy(), f, looks[s], T.wx()) end end end
    looks = {}
  end
  T.log("at x %.0f y %.0f", T.wx(), T.wy()); T.shot("z")
end)
