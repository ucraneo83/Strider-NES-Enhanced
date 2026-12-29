-- new ROM, from switching on: does the game ever read a byte that the new code wrote last in the shared RAM, or the other way round?
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local L = {}; for l in io.lines(os.getenv("ST").."/../build/u/s.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then L[n] = tonumber(a, 16) end end
  local function near(pc, a, n) return pc >= a and pc < a + n end
  local function ours(pc)
    if pc < 0xC000 then local b = T.r(0x5E); return b == 0xFB and pc >= 0xBEE1 and pc < 0xBFE0 or b == 0xF9 and near(pc, L.playerSprites, 40) end
    return near(pc, L.appendBlade, 53) or pc >= 0xDEC5 and pc < 0xE032 or pc >= 0xE871 and pc < 0xE92E or near(pc, L.lookHit, 30) or near(pc, L.keepCam, 14) or near(pc, L.showCam, 14) or near(pc, L.lookNew, 16) or near(pc, L.lookNew2, 30) or near(pc, L.lookNew3, 8) or near(pc, L.lookStore, 16) or near(pc, L.lookCell3, 21) end
  local last, bad, nb, own, other = {}, {}, 0, 0, {}
  for _, r in ipairs{{0x583, 0x5BE}, {0x640, 0x64F}, {0x4E5, 0x4F5}} do
    emu.addMemoryCallback(function(a, v) local pc = emu.getState()["cpu.pc"]; local o = ours(pc); last[a] = o and 1 or 2; if o then own = own + 1 elseif v ~= 0 then other[a] = (other[a] or 0) + 1 end end, emu.callbackType.write, r[1], r[2], emu.cpuType.nes)
    emu.addMemoryCallback(function(a, v) local pc = emu.getState()["cpu.pc"]; local o = ours(pc) and 1 or 2; if v == 0 and o == 2 or pc == 0xCB3B or pc == 0xCB3C or pc >= 0xBF39 and pc <= 0xBF3F and T.r(0x5E) == 0xFB then return end   -- the game reading 0 is what it expects; $CB3B and $BF3C are stores
      if last[a] and last[a] ~= o then nb = nb + 1; local k = string.format("%s reads %04X at pc %04X, stage %d", o == 1 and "new code" or "game", a, pc, T.r(0xCB)); bad[k] = bad[k] or T.frame end end, emu.callbackType.read, r[1], r[2], emu.cpuType.nes) end
  T.wait(200); T.press("start", 4, 200); while T.r(0xCB) ~= 0 or T.frame < 2300 do T.press("a", 4, 40) if T.frame > 4000 then error("stuck") end end
  T.wait(200); T.log("stage reached at frame %d", T.frame); local rnd = 77
  for i = 1, 50 do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.press(({"right+a","right","right+b","a+right","left","right+a","b","down+right+b"})[((rnd >> 16) % 8) + 1], 5 + (rnd >> 20) % 12, 2) end
  local o = {}; for a, n in pairs(other) do o[#o+1] = string.format("%04X:%d", a, n) end; table.sort(o); T.log("written by the game (not 0): %s", table.concat(o, " "))
  local k = {}; for s, f in pairs(bad) do k[#k+1] = string.format("%s, first at frame %d", s, f) end; table.sort(k); for i = 1, math.min(#k, 24) do T.log("  %s", k[i]) end
  T.check(nb == 0, "reads of the other side's bytes: %d; writes by the new code: %d", nb, own)
end)
