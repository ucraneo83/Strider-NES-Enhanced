-- walks right through the first rooms and logs slow stretches, the sounds started and the wrong colours that stay
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start("start"); local t0, snd, list, run = nil, {}, {}, 0; local ns, slow, shots = 0, 0, 0; local where = {}
  local function p(z) return T.r(z) + 256 * T.r(z+1) end
  local function rd(a) a = a & 0xFFFF; if a >= 0xC000 then return T.rom(15, a) else return T.rom(4, a) end end
  local function colour(x, y) local pg, yy = y // 240, y % 240; local scr = rd(p(0xA7) + pg * 8 + ((x >> 8) & 7)); local blk = rd(p(0xCE) + scr * 64 + ((yy >> 2) & 0x38) + ((x >> 5) & 7)); return (rd(p(0xCC) + blk * 5 + 4) >> (((yy >> 3) & 2) + ((x >> 4) & 1)) * 2) & 3 end
  T.onexec(0xC037, function() snd[#snd+1] = string.format("%02X", emu.getState()["cpu.a"]) end)
  T.onexec(0xC15E, function() local c = emu.getState()["cpu.cycleCount"]; if t0 then local d = c - t0; ns = ns + 1
      if d > 29780 then slow = slow + 1; run = run + 1; list[#list+1] = string.format("%d: %dk cam %d,%d y %d snd %s", T.frame, d // 1000, p(0x53B), T.r(0x53E) + 240 * T.r(0x53F), T.r(0x50B), table.concat(snd, " ")) else run = 0 end; snd = {} end end)
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  local lcx, lcy, rest, seen = nil, nil, 0, {}
  local plan = os.getenv("GO") or "right"; local f0 = T.frame
  for i = 1, tonumber(os.getenv("LEN") or 1100) do local k = i % 90; T.hold(k < 14 and plan.."+a" or k > 70 and "" or plan); T.w(0x569, 0x14); T.wait(1)
    if i % 100 == 0 then T.shot(string.format("s%04d", i)) end
    local cx, cy = p(0x53B), T.r(0x53E) + 240 * T.r(0x53F); if cx == lcx and cy == lcy then rest = rest + 1 else rest = 0 end; lcx, lcy = cx, cy
    if rest == 8 then local w = {}; for sy = 0, 224, 16 do for sx = 20, 236, 16 do local x, y = cx + sx, cy + sy; local yy = y % 240; local v = emu.read(0x23C0 + ((x >> 8) & 1) * 0x400 + (yy >> 5) * 8 + ((x >> 5) & 7), emu.memType.nesPpuMemory) >> (((yy >> 3) & 2) + ((x >> 4) & 1)) * 2 & 3; if v ~= colour(x, y) then w[#w+1] = sx..","..sy end end end
      if #w > 0 and shots < 6 then shots = shots + 1; T.log("frame %d at rest, camera %d,%d: %d wrong colours: %s", T.frame, cx, cy, #w, table.concat(w, " ")); T.shot("w"..shots); local q = {}; for a = 0x56E, 0x57D do q[#q+1] = string.format("%02X", T.r(a)) end; T.log("   queue %s | 134 %02X 194 %02X 158 %02X 1B8 %02X | loaded page %02X line %02X | E3 %02X 5B6 %02X CA %02X", table.concat(q, " "), T.r(0x134), T.r(0x194), T.r(0x158), T.r(0x1B8), T.r(0xA6), T.r(0xA5), T.r(0xE3), T.r(0x5B6), T.r(0xCA)) end end end
  T.log("%d steps in %d pictures, %d slow; camera %d,%d", ns, T.frame - f0, slow, p(0x53B), T.r(0x53E) + 240 * T.r(0x53F)); for i = 1, math.min(#list, 45) do T.log("  %s", list[i]) end end)
