-- does anything read or run the bytes of bank 5 that Enhanced Plus uses? A robot plays; run it with the classic ROM
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STG")); local hit, ctl = {}, 0; local base = 5 * 0x4000
  local function watch(a, b) emu.addMemoryCallback(function(x) hit[#hit+1] = x end, emu.callbackType.read, base + a - 0x8000, base + b - 0x8000, emu.cpuType.nes, emu.memType.nesPrgRom) end
  watch(0xA530, 0xA7FF); watch(0xB300, 0xB7FF); watch(0xBEBC, 0xBFDF)
  emu.addMemoryCallback(function() ctl = ctl + 1 end, emu.callbackType.read, base + 0x15A, base + 0x2FFF, emu.cpuType.nes, emu.memType.nesPrgRom)
  local rnd = 77; for i = 1, 110 do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.press(({"right+a","right","right+b","left+up","right+a","b","left","down+right"})[((rnd >> 16) % 8) + 1], 8 + (rnd >> 20) % 16, 2); if i == 60 then T.press("select", 4, 150); T.press("select", 4, 150) end end
  T.log("stage %d: control reads of the maps %d", T.r(0xCB), ctl); T.check(#hit == 0, "free stretches of bank 5 read: %d %s", #hit, #hit > 0 and string.format("%X", hit[1]) or "") end)
