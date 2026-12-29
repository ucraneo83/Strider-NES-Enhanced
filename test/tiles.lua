-- compares every background tile on the screen with the level map and counts wrong ones per screen line.
-- Also: how often the sprite copy happens while the game is still building the sprite list
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE"))
  local function p(z) return T.r(z) + 256 * T.r(z+1) end
  local bank = (T.rom(15, 0xCE19 + T.r(0xCB)) + 8) & 15
  local function rd(a) a = a & 0xFFFF; if a >= 0xC000 then return T.rom(15, a) elseif a >= 0x8000 then return T.rom(bank, a) else return T.r(a) end end
  local cache = {}
  local function want(x, y)                      -- tile of the world at pixel x, y (y counts 240 lines a page)
    local k = (y >> 3) * 4096 + (x >> 3); local c = cache[k]; if c then return c end
    local pg, yy = y // 240, y % 240; local scr = rd(p(0xA7) + pg * 8 + ((x >> 8) & 7))
    local blk = rd(p(0xCE) + scr * 64 + ((yy >> 2) & 0x38) + ((x >> 5) & 7))
    local meta = rd(p(0xCC) + blk * 5 + ((yy >> 3) & 2) + ((x >> 4) & 1))
    c = (meta * 4 + ((x & 8 ~= 0) and 2 or 0) + ((yy & 8 ~= 0) and 1 or 0)) & 255; cache[k] = c; return c end
  local function colour(x, y) local pg, yy = y // 240, y % 240; local scr = rd(p(0xA7) + pg * 8 + ((x >> 8) & 7)); local blk = rd(p(0xCE) + scr * 64 + ((yy >> 2) & 0x38) + ((x >> 5) & 7))
    return (rd(p(0xCC) + blk * 5 + 4) >> (((yy >> 3) & 2) + ((x >> 4) & 1)) * 2) & 3 end
  local colframes, colbad, vert, lastcy = 0, 0, 0, nil
  local function colours() local cx, cy = T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F); if cy % 16 ~= 0 then return end
    colframes = colframes + 1; local w = 0
    for sy = 0, 224, 16 do for sx = 20, 236, 16 do local x, y = cx + sx, (cy + sy) % 240
      local v = emu.read(0x23C0 + ((x >> 8) & 1) * 0x400 + (y >> 5) * 8 + ((x >> 5) & 7), emu.memType.nesPpuMemory) >> (((y >> 3) & 2) + ((x >> 4) & 1)) * 2 & 3
      if v ~= colour(x, cy + sy) then w = w + 1 end end end
    if w > 0 then colbad = colbad + 1; if colbad < 3 then T.shot("colour"..colbad) end
      if os.getenv("TRACE") then local n = 0; for a = 0x56E, 0x57D do if T.r(a) > 0 then n = n + 1 end end; local first; for sy = 0, 224, 16 do for sx = 20, 236, 16 do local x, y = cx + sx, (cy + sy) % 240
        local v = emu.read(0x23C0 + ((x >> 8) & 1) * 0x400 + (y >> 5) * 8 + ((x >> 5) & 7), emu.memType.nesPpuMemory) >> (((y >> 3) & 2) + ((x >> 4) & 1)) * 2 & 3; if v ~= colour(x, cy + sy) and not first then first = sx..","..sy end end end
        T.log("COLOUR picture %d: %d places, first at %s; camera %d,%d loaded %d:%d steps waiting %d, to send %02X %02X %02X %02X", T.frame, w, first, cx, cy, T.r(0xA6), T.r(0xA5), n, T.r(0x134), T.r(0x194), T.r(0x158), T.r(0x1B8)) end end end
  local lines, frames, bad, still, stillbad, building, half, nmis = {}, 0, 0, 0, 0, false, 0, 0
  T.onexec(0xC853, function() building = true end); T.onexec(0xC834, function() building = false end)
  T.onexec(0xC10F, function() nmis = nmis + 1; if building then half = half + 1 end end)
  local lcx, lcy, hx; local hist, prev, shown = {}, {}, 0
  local function check()
    local cx, cy = T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F); local wrong = 0
    for sy = 4, 236, 8 do local y = cy + sy; local w = 0
      for sx = 12, 244, 16 do local x = cx + sx; local a = 0x2000 + ((x >> 8) & 1) * 0x400 + ((y % 240) >> 3) * 32 + ((x & 255) >> 3)
        if emu.read(a, emu.memType.nesPpuMemory) ~= want(x, y) then w = w + 1 end end
      if w > 0 then lines[sy // 8] = (lines[sy // 8] or 0) + 1; wrong = wrong + w end end
    local st = string.format("cam %d (rest %d) loaded %d page %d, steps waiting %d, wrong %d, dir %02X", cy, cy % 8, T.r(0xA5), T.r(0xA6), (function() local n = 0; for a = 0x56E, 0x57D do if T.r(a) > 0 then n = n + 1 end end return n end)(), wrong, T.r(0xCA))
    local dy = lcy and cy - lcy or 0; hist[dy] = (hist[dy] or 0) + 1; hx = hx or 0
    if os.getenv("TRACE") and wrong > 12 and shown < 40 then if shown == 0 then for _, l in ipairs(prev) do T.log("      %s", l) end end; shown = shown + 1; T.log("%5d dy %d %s", frames, dy, st) end
    prev[#prev+1] = string.format("%d dy %d %s", frames, dy, st); if #prev > 14 then table.remove(prev, 1) end
    frames = frames + 1; if wrong > 0 then bad = bad + 1 end
    if cx == lcx and cy == lcy then still = still + 1; if wrong > 0 then stillbad = stillbad + 1 end end
    if lcy and cy ~= lcy then vert = vert + 1 else colours() end; lcx, lcy = cx, cy; return wrong end
  T.log("at the start: %d wrong tiles, camera %d,%d (y mod 8 = %d)", check(), T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F), T.r(0x53E) % 8); T.shot("start")
  local rnd = tonumber(os.getenv("SEED") or 777)
  local cb0 = T.r(0xCB)
  if os.getenv("VERT") then                       -- the camera's vertical speed (256 = 1 line) as in jumps and falls, given to the game's own camera code
    local ARC = {-1664,-1664,-1664,-1152,-1152,-896,-896,-384,-128,-128,128,128,128,256,256,256,512,512,768,1280,1280,1536,1536}
    local seq, k, mode, r = {}, 1, 1, 9
    T.onexec(0x8C03, function() if T.r(0x5E) ~= 0xF9 then return end
      local cy = T.r(0x53E) + 240 * T.r(0x53F)
      if k > #seq then r = (r * 1103515245 + 12345) & 0x7FFFFFFF; seq, k = {}, 1; local m = (r >> 16) % 5; local up = cy > 1000 or cy > 500 and m < 2
        for n = 1, 16 + (r >> 20) % 20 do seq[n] = 0 end
        if m == 4 then for _, v in ipairs(ARC) do seq[#seq+1] = v end
        else for _ = 1, 10 + (r >> 12) % 30 do seq[#seq+1] = (up and -1 or 1) * ({384, 768, 1280, 1536})[m + 1] end end
        local e = 0; for _, v in ipairs(seq) do e = e + v end; e = (e + T.r(0x53D) + 256 * (cy % 8)) % 2048      -- end on a multiple of 8, as on a floor
        if e > 1024 then e = e - 2048 end; seq[#seq+1] = -(e // 2); seq[#seq+1] = -(e - e // 2) end
      local v = seq[k] & 0xFFFF; k = k + 1; T.w(0x514, v & 255); T.w(0x515, v >> 8) end) end
  for i = 1, tonumber(os.getenv("LEN") or 55) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF
    T.hold((os.getenv("CLIMB") and {"right+up+a","up","up+right","right+a","up","left+up+a","left+a","down+right"} or os.getenv("STATE") and {"right+a","right","right+a","right+b","left","left+a","right","down"} or {"right+a","right","right","right+b","","right+a","left+a","down"})[(rnd >> 16) % 8 + 1]); T.w(0x569, 0x64)
    if T.r(0xCB) ~= cb0 or T.r(0xA0) & 0x80 == 0 or T.r(0x500) & 0x40 ~= 0 then T.log("stage left after %d pictures (CB=%d)", frames, T.r(0xCB)); break end
    for _ = 1, 6 + (rnd >> 20) % 12 do
      T.wait(1); check() end
end
  local l = {}; for k = 0, 29 do if lines[k] then l[#l+1] = k..":"..lines[k] end end
  T.log("%d frames, %d with wrong tiles; camera still in %d, wrong in %d of those", frames, bad, still, stillbad)
  T.log("wrong by screen row (0 = top): %s", table.concat(l, " "))
  T.log("camera moved up or down in %d pictures; colours checked in %d, wrong in %d", vert, colframes, colbad)
  local h = {}; for k, v in pairs(hist) do h[#h+1] = {k, v} end; table.sort(h, function(a, b) return a[1] < b[1] end); local z = {}; for _, q in ipairs(h) do z[#z+1] = q[1]..":"..q[2] end; T.log("camera lines per picture: %s", table.concat(z, " "))
  T.log("sprite copies %d, of these in the middle of building the list %d", nmis, half); T.shot("end")
end)
