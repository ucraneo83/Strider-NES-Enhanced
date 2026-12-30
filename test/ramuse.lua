-- which bytes of $0100-$07FF does the game never read and never write anything but 0 to? Writes of 0 are listed apart (clearing).
-- BOOT=1: title, briefing and a new game; BOOT=2: the same, then the password screen; else: play with the menu, from the start state
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local use, zero = {}, {}; local boot = os.getenv("BOOT")
  if not boot then T.start() end
  emu.addMemoryCallback(function(a) use[a] = true end, emu.callbackType.read, 0x100, 0x7FF, emu.cpuType.nes)
  emu.addMemoryCallback(function(a, v) if v ~= 0 then use[a] = true elseif T.frame > 12 then zero[a] = true end end, emu.callbackType.write, 0x100, 0x7FF, emu.cpuType.nes)
  if boot then
    T.wait(1500)                                                -- the title and what it shows by itself
    if boot == "2" then T.press("select", 4, 30); T.press("down", 4, 30) end
    T.press("start", 4, 200); local f = T.frame
    while T.r(0xCB) ~= 0 or T.frame < f + 1900 do T.press("a", 4, 40) if T.frame > f + 3500 then T.log("stage not reached"); break end end
    T.wait(300); T.shot("end")
  else
    local rnd = tonumber(os.getenv("SEED") or 12345)
    for i = 1, tonumber(os.getenv("LEN") or 60) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64)
      if i % 20 == 0 then T.press("start", 4, 90); T.press("down", 4, 20); T.press("start", 4, 90) end
      T.press(({"right+a","right","right+b","a+right","left+up","right+a","b","down+right"})[((rnd >> 16) % 8) + 1], 5 + (rnd >> 20) % 12, 2) end
  end
  local out, a = {}, 0x100
  while a < 0x800 do if not use[a] then local b, z = a, zero[a]; while b < 0x7FF and not use[b+1] and zero[b+1] == z do b = b + 1 end
      if b - a >= 6 then out[#out+1] = string.format("%04X-%04X%s", a, b, z and "(cleared)" or "") end; a = b end a = a + 1 end
  T.log("never used: %s", table.concat(out, " "))
end)
