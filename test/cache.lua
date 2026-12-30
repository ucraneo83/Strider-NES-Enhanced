-- The tile memory and the blade in the real game (tilecache_a.s, blade3.s).
-- NEW=0 (original ROM): does anything use the RAM they were given? With BOOT=1 from switching on, else in play.
-- NEW=1: every remembered answer against the map in ROM, and $5E against the bank that is really switched in.
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local new = os.getenv("NEW") ~= "0"
  local L = {}; if new then for l in io.lines(os.getenv("ST").."/../build/u/s.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then L[n] = tonumber(a, 16) end end end
  local uses, who = 0, {}
  local function watch(a, b)
    local function f(ad, v) if T.frame < 12 then return end local pc = emu.getState()["cpu.pc"]; uses = uses + 1; who[string.format("%04X>%04X", pc, ad)] = true end
    emu.addMemoryCallback(f, emu.callbackType.write, a, b, emu.cpuType.nes); emu.addMemoryCallback(f, emu.callbackType.read, a, b, emu.cpuType.nes) end
  if os.getenv("BOOT") then
    if not new then watch(0x583, 0x5BE); watch(0x640, 0x64F); watch(0x4E5, 0x4F5) end
    T.wait(200); T.press("start", 4, 200); while T.r(0xCB) == 6 or T.frame < 450 do T.press("a", 4, 40) if T.frame > 4000 then error("stuck") end end
    T.wait(400)
  else T.start(os.getenv("STATE")); if not new then watch(0x583, 0x5BE); watch(0x640, 0x64F); watch(0x4E5, 0x4F5) end end
  local newn, newbad = 0, 0; local hits, miss, wrong, wbank, badcount = 0, 0, 0, 0, 0
  if new then
    local function p(z) return T.r(z) + 256 * T.r(z+1) end
    local function want()                          -- the shape by the original's own steps
      local bank = (T.rom(15, 0xCE19 + T.r(0xCB)) + 8) & 15
      local function rd(a) a = a & 0xFFFF; if a >= 0xC000 then return T.rom(15, a) elseif a >= 0x8000 then return T.rom(bank, a) else return T.r(a) end end
      local row, col, y, x = T.r(1), T.r(0x0A), T.r(7), T.r(9)
      local blk = rd(p(0xCE) + rd(p(0xA7) + row * 8 + col) * 64 + ((y >> 2) & 0x38) + (x >> 5))
      local ty = T.r(0x600 + rd(p(0xCC) + blk * 5 + ((y >> 3) & 2) + ((x >> 4) & 1)))
      local s = T.rom(15, 0xDE85 + ((ty * 2) & 255) + ((y >> 3) & 1)); if x & 8 == 0 then s = s >> 4 end; return s & 15 end
    local function realbank()                      -- compare what the CPU sees with the ROM banks
      local n = 0; for b = 0, 15 do local ok = true
        for a = 0x8000, 0xBF00, 0x3B do if emu.read(a, emu.memType.nesDebug) ~= T.rom(b, a) then ok = false; break end end
        if ok then return b end end return -1 end
    local due = nil             -- a cell looked up anew ends in lookHit too; $01 is used for something else by then, so what is due is worked out before
    T.onexec(L.lookMap, function() due = want() end)
    T.onexec(L.lookHit, function() if due then newn = newn + 1; if due ~= T.r(2) then newbad = newbad + 1 end; due = nil; return end; hits = hits + 1
      if want() ~= T.r(2) then wrong = wrong + 1; if wrong < 5 then T.log("wrong: row %d col %d line %d pixel %d: %X, map says %X", T.r(1), T.r(0x0A), T.r(7), T.r(9), T.r(2), want()) end end
      if hits % 20 == 0 and realbank() ~= ((T.r(0x5E) + 8) & 15) then wbank = wbank + 1; if wbank < 5 then T.log("bank: $5E = %02X, real bank %d", T.r(0x5E), realbank()) end end end)
    T.onexec(L.lookMap, function() miss = miss + 1 end)
    T.onexec(L.appendBlade, function() if T.r(0x5B5) > 32 or T.r(0x5B5) % 4 ~= 0 then badcount = badcount + 1 end end)
  end
  local l0, f0, rnd = T.logic, T.frame, tonumber(os.getenv("SEED") or 12345)
  for i = 1, tonumber(os.getenv("LEN") or 70) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64)
    T.press(({"right+a","right","right+b","a+right","left","right+a","b","down+right"})[((rnd >> 16) % 8) + 1], 5 + (rnd >> 20) % 12, 2) end
  T.log("%d frames, %d dropped, x %.0f, stage %d", T.frame - f0, T.frame - f0 - (T.logic - l0), T.wx(), T.r(0xCB))
  if new then
    T.check(hits > 0 and wrong == 0, "remembered tiles: %d used, %d looked up again (%d in 100 remembered), %d wrong", hits, miss, 100 * hits // math.max(1, hits + miss), wrong)
    T.check(newn > 0 and newbad == 0, "cells looked up anew: %d, %d wrong", newn, newbad)
    T.check(wbank == 0, "$5E right at the look-up: %d checked, %d wrong", hits // 20, wbank)
    T.check(badcount == 0, "blade counter always whole sprites, at most 8: %d bad", badcount)
  else local l = {}; for k in pairs(who) do l[#l+1] = k end; table.sort(l)
    T.check(uses == 0, "original's uses of $0583-05BE, $0640-064F, $04E5-04F5: %d  %s", uses, table.concat(l, " ", 1, math.min(#l, 20))) end
  T.shot("end")
end)
