-- original ROM: does the game ever read the places Enhanced Plus uses for the packed directions and the unpacker? A robot plays stage STG (or boot: title, story, start)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() local hit = {}
  for _, w in ipairs{{13, 0x9F10, 0xA37F}, {13, 0xA3C0, 0xA4FF}, {13, 0xA540, 0xA7FF}, {12, 0xB640, 0xB7FF}, {8, 0x8D50, 0x8E8F}, {3, 0xA25B, 0xA2FF}, {5, 0xBA1E, 0xBAB5}, {5, 0xB300, 0xB84D}, {5, 0xA530, 0xA7FF}} do local b = w[1] * 0x4000 - 0x8000
    emu.addMemoryCallback(function(x) hit[#hit+1] = string.format("%d:%04X", x // 0x4000, x % 0x4000 + 0x8000) end, emu.callbackType.read, b + w[2], b + w[3], emu.cpuType.nes, emu.memType.nesPrgRom) end
  local control = 0; emu.addMemoryCallback(function() control = control + 1 end, emu.callbackType.read, 12 * 0x4000, 12 * 0x4000 + 0x363F, emu.cpuType.nes, emu.memType.nesPrgRom)      -- the rest of bank 12 is read: the watch works
  local stg = os.getenv("STG"); if stg == "boot" then T.wait(1500); T.press("start", 4, 200); for i = 1, 40 do T.press("a", 4, 40) end else T.start(stg) end
  local rnd = tonumber(os.getenv("SEED") or 99); for i = 1, tonumber(os.getenv("N") or 90) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.press(({"right+a","right","right+b","left+up","right+a","b","left","down+right"})[((rnd >> 16) % 8) + 1], 8 + (rnd >> 20) % 16, 2)
    if i == 40 then T.press("select", 4, 150); T.press("select", 4, 150) end end
  T.log("%s, stage %d: other reads of bank 12: %d", stg, T.r(0xCB), control); T.check(#hit == 0, "free places read %d times %s", #hit, hit[1] or "") end)
