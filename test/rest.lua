-- a robot plays; whenever the camera has rested for 8 pictures, all colours and tiles inside the screen (lines 16 to 223) are compared with the level
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE") or "start"); local function p(z) return T.r(z) + 256 * T.r(z+1) end; local bank = (T.rom(15, 0xCE19 + T.r(0xCB)) + 8) & 15; local cb = T.r(0xCB)
  local function rd(a) a = a & 0xFFFF; if a >= 0xC000 then return T.rom(15, a) elseif a >= 0x8000 then return T.rom(bank, a) else return T.r(a) end end
  local function at(x, y) local pg, yy = y // 240, y % 240; local scr = rd(p(0xA7) + pg * 8 + ((x >> 8) & 7)); local b = p(0xCC) + rd(p(0xCE) + scr * 64 + ((yy >> 2) & 0x38) + ((x >> 5) & 7)) * 5; local q = ((yy >> 3) & 2) + ((x >> 4) & 1)
    return (rd(b + 4) >> q * 2) & 3, (rd(b + q) * 4 + ((x & 8 ~= 0) and 2 or 0) + ((yy & 8 ~= 0) and 1 or 0)) & 255 end
  local ppu = emu.memType.nesPpuMemory; local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local lx, ly, rest, n, bad, badt, shots, left = nil, nil, 0, 0, 0, 0, 0, 0; local dir, still, px = "right", 0, 0
  for i = 1, tonumber(os.getenv("LEN") or 2400) do
    if T.r(0xCB) ~= cb then T.log("stage left at picture %d", i); break end
    if left == 0 then left = 10 + rand(30); local k = rand(10); if math.abs(T.wx() - px) < 6 then still = still + 1 else still = 0 end; px = T.wx(); if still > 2 then dir = dir == "right" and "left" or "right"; still = 0 end
      T.hold(k < 4 and dir or k < 7 and dir.."+a" or k == 7 and "b" or k == 8 and "down+"..dir or "") end
    left = left - 1; T.w(0x569, 0x14); T.wait(1); local cx, cy = p(0x53B), T.r(0x53E) + 240 * T.r(0x53F); if cx == lx and cy == ly then rest = rest + 1 else rest = 0 end; lx, ly = cx, cy
    if rest == 8 and T.r(0xFF) == 0 and T.r(0x500) & 0x40 == 0 then n = n + 1; local w, t = 0, 0
      for sy = 16, 216, 8 do for sx = 12, 244, 16 do local x, y = cx + sx, cy + sy; local yy = y % 240; local base = 0x2000 + ((x >> 8) & 1) * 0x400; local c, tile = at(x, y)
        if (emu.read(base + 0x3C0 + (yy >> 5) * 8 + ((x >> 5) & 7), ppu) >> (((yy >> 3) & 2) + ((x >> 4) & 1)) * 2 & 3) ~= c then w = w + 1 end
        if emu.read(base + (yy >> 3) * 32 + ((x & 255) >> 3), ppu) ~= tile then t = t + 1 end end end
      if w > 0 then bad = bad + 1; if shots < 3 then shots = shots + 1; T.shot("bad"..shots); T.log("camera %d,%d: %d wrong colours", cx, cy, w) end end; if t > 0 then badt = badt + 1 end end end
  T.log("STAGE %d: camera at rest %d times, wrong colours %d times, wrong tiles %d times", cb, n, bad, badt) end)
