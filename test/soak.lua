-- a robot plays a stage for LEN pictures at normal speed: random buttons, turning back when he is stuck, health kept full.
-- Counts dropped pictures, wrong tiles while the camera rests (3 pictures or more), scenes and stages visited, and stops of the game loop
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13
  local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local function p(z) return T.r(z) + 256 * T.r(z+1) end
  local cb, bank, cache
  local function want(x, y) local k = (y >> 3) * 4096 + (x >> 3); local c = cache[k]; if c then return c end
    local function rd(a) a = a & 0xFFFF; if a >= 0xC000 then return T.rom(15, a) elseif a >= 0x8000 then return T.rom(bank, a) else return T.r(a) end end
    local pg, yy = y // 240, y % 240; local scr = rd(p(0xA7) + pg * 8 + ((x >> 8) & 7)); local blk = rd(p(0xCE) + scr * 64 + ((yy >> 2) & 0x38) + ((x >> 5) & 7))
    local m = rd(p(0xCC) + blk * 5 + ((yy >> 3) & 2) + ((x >> 4) & 1)); c = (m * 4 + ((x & 8 ~= 0) and 2 or 0) + ((yy & 8 ~= 0) and 1 or 0)) & 255; cache[k] = c; return c end
  local LEN = tonumber(os.getenv("LEN") or 3000); local f0, l0 = T.frame, T.logic
  local rest, lcx, lcy, checked, bad, badrows, shots, minx, maxx, miny, maxy = 0, nil, nil, 0, 0, {}, 0, 9e9, 0, 9e9, 0
  local t0, slow, tot, hist, ev = nil, 0, 0, {}, {}
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; tot = tot + 1; if c > 29780 then slow = slow + 1; local k = math.min(c // 2000 * 2, 60); hist[k] = (hist[k] or 0) + 1
      local n = 0; for i = 0, 63 do if T.r(0x700 + 4*i) < 0xEF then n = n + 1 end end; local e = string.format("%02X", T.r(0xD6)); ev[e] = (ev[e] or 0) + 1; if #ev < 40 and c > 34000 then ev[#ev+1] = string.format("%d:%d s%d ev%s sw%d A0%02X", T.frame, c, n, e, T.r(0x542), T.r(0xA0)) end end end; t0 = nil end)
  local dir, stuck, lx, hangs, ll, lf, visited, inplay, dropped = "right", 0, nil, 0, T.logic, T.frame, {}, 0, 0
  local cyc, cur, last, lc, np, ref = {}, {}, nil, nil, 0, nil           -- AT0, AT1: profile of the slow steps between these pictures
  local a0, a1 = tonumber(os.getenv("AT0") or 1e9), tonumber(os.getenv("AT1") or 0)
  local function prof(a) local c = emu.getState()["cpu.cycleCount"]; if last then cur[last] = (cur[last] or 0) + c - lc end; last = a >= 0xC000 and a or a + (((T.r(0x5E) + 8) & 15) << 16); lc = c end
  if a1 > 0 then T.onexec(0xC169, function() cur = {}; last = nil end)
    T.onexec(0xC15E, function() local n = 0; for _, c in pairs(cur) do n = n + c end; if n > 29780 then np = np + 1; for a, c in pairs(cur) do cyc[a] = (cyc[a] or 0) + c end end; cur = {}; last = nil end) end
  while T.frame - f0 < LEN do
    local act = rand(10); local b = dir; if act < 3 then b = dir.."+a" elseif act == 3 then b = dir.."+b" elseif act == 4 then b = "up+"..dir.."+a" elseif act == 5 then b = "down" elseif act == 6 then b = "b" end
    T.hold(b); T.w(0x569, 0x64)
    for _ = 1, 6 + rand(14) do local l = T.logic
      if T.frame >= a0 and T.frame < a1 and not ref then ref = {emu.addMemoryCallback(prof, emu.callbackType.exec, 0x8000, 0xC15D, emu.cpuType.nes), emu.addMemoryCallback(prof, emu.callbackType.exec, 0xC169, 0xFFFF, emu.cpuType.nes)} end   -- not the waiting loop
      if ref and T.frame >= a1 then emu.removeMemoryCallback(ref[1], emu.callbackType.exec, 0x8000, 0xC15D, emu.cpuType.nes); emu.removeMemoryCallback(ref[2], emu.callbackType.exec, 0xC169, 0xFFFF, emu.cpuType.nes); ref = nil; a0 = 1e9
        local fh = io.open(T.out.."/prof.txt", "w"); fh:write(math.max(np, 1), " 0\n"); for a, c in pairs(cyc) do fh:write(string.format("%d %04X %d\n", a >> 16, a & 0xFFFF, c)) end fh:close(); T.log("profile of %d slow steps", np) end
      T.wait(1)
      local play = T.r(0xCB) ~= 6 and T.r(0xCB) ~= 5 and T.r(0xA0) == 0x80 and T.r(0x500) & 0x04 == 0 and T.r(0x46) & 0x18 == 0x18
      if T.r(0xCB) ~= cb then cb = T.r(0xCB); bank = (T.rom(15, 0xCE19 + cb) + 8) & 15; cache = {}; rest = 0; visited[#visited+1] = cb.."@"..(T.frame - f0) end
      if play then inplay = inplay + 1; if T.logic == l then dropped = dropped + 1 end
        local cx, cy = T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F); minx = math.min(minx, cx); maxx = math.max(maxx, cx); miny = math.min(miny, cy); maxy = math.max(maxy, cy)
        if cx == lcx and cy == lcy then rest = rest + 1 else rest = 0 end; lcx, lcy = cx, cy
        if rest == 12 then checked = checked + 1; local w = 0
          for sy = 4, 236, 8 do if cy % 8 == 0 or (sy > 8 and sy < 232) then for sx = 12, 244, 16 do local x, y = cx + sx, cy + sy; local a = 0x2000 + ((x >> 8) & 1) * 0x400 + ((y % 240) >> 3) * 32 + ((x & 255) >> 3)
            if emu.read(a, emu.memType.nesPpuMemory) ~= want(x, y) then w = w + 1; badrows[sy // 8] = (badrows[sy // 8] or 0) + 1 end end end end
          if w > 0 then bad = bad + 1; if shots < 3 then shots = shots + 1; T.shot("bad"..shots); T.log("wrong at rest: %d tiles, stage %d camera %d,%d loaded %d:%d frame %d", w, cb, cx, cy, T.r(0xA6), T.r(0xA5), T.frame) end end end
      else rest = 0 end end
    local x = T.wx(); if lx and math.abs(x - lx) < 2 then stuck = stuck + 1 else stuck = 0 end; lx = x
    if stuck > 5 + rand(6) then dir = dir == "right" and "left" or "right"; stuck = 0 end
    if T.logic == ll then if T.frame - lf > 240 then hangs = hangs + 1; if hangs == 1 then T.shot("hang"); T.log("no game step for 240 pictures: stage %d A0=%02X 0500=%02X frame %d", T.r(0xCB), T.r(0xA0), T.r(0x500), T.frame) end; T.press("start", 4, 20); T.press("a", 4, 20); lf = T.frame end else ll, lf = T.logic, T.frame end end
  local r = {}; for k = 0, 29 do if badrows[k] then r[#r+1] = k..":"..badrows[k] end end
  local h = {}; for k = 28, 60, 2 do if hist[k] then h[#h+1] = k.."k:"..hist[k] end end; local v = {}; for k, n in pairs(ev) do if type(k) == "string" then v[#v+1] = k..":"..n end end
  T.log("slow steps %d of %d; cycles %s; map steps %s; the longest: %s", slow, tot, table.concat(h, " "), table.concat(v, " "), table.concat(ev, ", "):sub(1, 700))
  T.log("%d pictures of play, %d dropped (%.2f in 100); camera x %d-%d y %d-%d; rests checked %d, wrong %d (rows %s); stops %d; stages %s", inplay, dropped, 100 * dropped / math.max(1, inplay), minx, maxx, miny, maxy, checked, bad, table.concat(r, " "), hangs, table.concat(visited, " "):sub(1, 120)); T.shot("end")
end)
