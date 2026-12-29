-- which sprite tiles ($0000-0FFF) are written or shown, and is the free part of bank 13 ever read? A robot plays, opens the menu once
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() local used, wr, hit = {}, {}, {}; local base = 13 * 0x4000
  local function watch(a, b) emu.addMemoryCallback(function(x) hit[#hit+1] = x end, emu.callbackType.read, base + a - 0x8000, base + b - 0x8000, emu.cpuType.nes, emu.memType.nesPrgRom) end
  watch(0xA000, 0xA37F); watch(0xA3C0, 0xA4FF); watch(0xA540, 0xA7FF)
  emu.addMemoryCallback(function(a) wr[a >> 4] = true end, emu.callbackType.write, 0, 0xFFF, emu.cpuType.nes, emu.memType.nesPpuMemory)
  local stg = os.getenv("STG"); if stg == "boot" then T.wait(300); T.press("start", 4, 200); for i = 1, 30 do T.press("a", 4, 40) end else T.start(stg) end
  local rnd = 99; for i = 1, tonumber(os.getenv("N") or 70) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.press(({"right+a","right","right+b","left+up","right+a","b","left","down+right"})[((rnd >> 16) % 8) + 1], 8 + (rnd >> 20) % 16, 2)
    for s = 0, 252, 4 do if T.r(0x700 + s) < 0xEF then used[T.r(0x701 + s)] = true end end; if i == 40 then T.press("select", 4, 150); T.press("select", 4, 150) end end
  local function list(t) local r, a = {}, 0; while a < 256 do if t[a] then local b = a; while t[b + 1] do b = b + 1 end; r[#r+1] = string.format("%02X-%02X", a, b); a = b end; a = a + 1 end; return table.concat(r, " ") end
  T.log("stage %s CB %d | shown %s", stg, T.r(0xCB), list(used)); T.log("  written %s", list(wr)); T.check(#hit == 0, "free part of bank 13 read %d times %s", #hit, hit[1] and string.format("%X", hit[1]) or "")
  if stg == "start" then local h = io.open(T.out.."/chr.bin", "wb"); for a = 0, 0xFFF do h:write(string.char(emu.read(a, emu.memType.nesPpuMemory))) end; h:close() end end)
