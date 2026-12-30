-- Enhanced Plus, any stage: a robot plays with the arrow. PROG = progress; ART = the drawing (192 bytes). In every picture that shows the arrow its four tiles must be the right ones,
-- and at the end the map page: the switch off and on
local T = dofile(os.getenv("ST").."/lib.lua"); local E = os.getenv; local cart = emu.memType.nesSaveRam
T.run(function() T.start(E("STATE")); local a = 0x48B; for v in E("PROG"):gmatch("%x%x") do T.w(a, tonumber(v, 16)); a = a + 1 end; T.w(0x4FC, 1)
  local art = io.open(E("ART"), "rb"):read("a"); local seen, bad, none, dirs, n = 0, 0, 0, {}, 0; local rnd = tonumber(E("SEED") or 5)
  -- judged by what the picture chip has just shown (its own sprite list and tiles), not by the list being prepared for the next picture
  local MAP = {[0]={0,1,2,3},{0,1,2,3},{0,1,2,3},{0x82,0x83,0x80,0x81},{0x82,0x83,0x80,0x81},{0xC3,0xC2,0xC1,0xC0},{0x41,0x40,0x43,0x42},{0x41,0x40,0x43,0x42}}; local SHAPE = {[0]=1,3,2,3,1,3,2,3}
  local oam, ppu = emu.memType.nesSpriteRam, emu.memType.nesPpuMemory
  local function whole(d) for q = 0, 3 do if emu.read(0xF1 + q * 4, oam) ~= 0x58 + (MAP[d][q+1] & 3) or emu.read(0xF2 + q * 4, oam) & 0xC0 ~= MAP[d][q+1] & 0xC0 then return false end end
    for q = 0, 63 do if emu.read(0x580 + q, ppu) ~= art:byte((SHAPE[d] - 1) * 64 + q + 1) then return false end end return true end
  local function look() n = n + 1; if T.r(0x4A0) ~= 0 or T.r(0xFF) ~= 0 or T.r(0x524) ~= 0 then return end
    local tile = emu.read(0xF1, oam); if emu.read(0xF0, oam) >= 0xEF or tile < 0x58 or tile > 0x5B then none = none + 1; return end
    seen = seen + 1; local d; for k = 0, 7 do if whole(k) then d = k; break end end
    if d then dirs[d] = (dirs[d] or 0) + 1 else bad = bad + 1; if bad < 4 then T.shot("bad"..bad); T.log("frame %d: tiles loaded %d, wanted direction %d, list being prepared %02X %02X", T.frame, emu.read(0x3C, cart), emu.read(0x3E, cart), T.r(0x7F0), T.r(0x7F1)) end end end
  for i = 1, tonumber(E("N") or 45) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.hold(({"right+a","right","right+b","left+up","right+a","b","left","down+right"})[((rnd >> 16) % 8) + 1])
    for _ = 1, 8 + (rnd >> 20) % 16 do T.wait(1); look() end; if i % 9 == 1 then T.shot(string.format("p%02d", i)) end end
  local s = {}; for d, k in pairs(dirs) do s[#s+1] = d..":"..k end; T.log("stage %d: arrow in %d pictures, none in %d; directions %s", T.r(0xCB), seen, none, table.concat(s, " ")); T.check(bad == 0, "wrong tiles in %d pictures", bad); T.check(seen > 100, "arrow seen")
  T.hold(""); T.wait(60); T.press("select", 4, 150); T.press("start", 4, 150); T.shot("q1map"); T.press("up", 4, 30); T.shot("q2off"); T.check(emu.read(0x1EE1, cart) == 1, "switched off"); T.press("b", 4, 150); T.press("select", 4, 170)
  local off = 0; for _ = 1, 60 do T.wait(1); if T.r(0x7F0) < 0xEF and T.r(0x7F1) >= 0x58 and T.r(0x7F1) <= 0x5B then off = off + 1 end end; T.shot("q3play"); T.check(off == 0, "arrow in %d pictures although it is off", off) end)
