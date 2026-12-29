-- a player who follows the arrow: the direction comes only from the arrow on the screen, the ground near Strider (GRID, from the
-- game's map) only says when to jump. Until the byte GOAL has the bits BITS. Health is kept up. Ends with a state for the next part.
local T = dofile(os.getenv("ST").."/lib.lua"); local wr = emu.memType.nesSaveRam; local E = os.getenv
local G = {}; for l in io.open(E("GRID")):lines() do local r = {}; for v in l:gmatch("%d+") do r[#r+1] = tonumber(v) end; G[#G+1] = r end
local function k(x, y) if y < 0 then return 0 end; local r = G[y+1]; return r and r[x+1] or 3 end
local SOL = {[1]=1,[2]=1,[3]=1,[7]=1,[9]=1,[10]=1,[11]=1,[14]=1,[16]=1}; local function wall(x, y) local c = k(x, y); return c == 3 or c == 7 or c == 11 or c == 16 end
local function ground(x, y) return SOL[k(x, y)] or k(x, y) == 15 end
local ART = E("ART") and io.open(E("ART"), "rb"):read("a"); local DIRS; if E("DIRS") then DIRS = {}; for l in io.open(E("DIRS")):lines() do local r = {}; for v in l:gmatch("%d+") do r[#r+1] = tonumber(v) end; DIRS[#DIRS+1] = r end end   -- a ROM without the arrow: the same directions from a file
T.run(function() T.start(E("STATE") or "start"); T.wait(30); for a, v in (E("POKE") or ""):gmatch("(%x+)=(%x+)") do T.w(tonumber(a, 16), tonumber(v, 16)) end; T.wait(40); local GOAL, BITS = tonumber(E("GOAL") or "0x48E"), tonumber(E("BITS") or "0x80")
  local rnd = tonumber(E("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local n, none, hits, lost, trail, last, h0 = 0, 0, 0, 0, {}, nil, T.r(0x569); local s, jump, wig, wh, ax, ay, at, down = 1, 0, 0, "", 0, 0, 0, 0; local LEN = tonumber(E("LEN") or 3300); local done; local SEE; if E("SEE") then local a, b = E("SEE"):match("(%d+),(%d+)"); SEE = {a * 8 + 4, b * 8 + 7} end
  while n < LEN do n = n + 1; if T.r(0xCB) ~= 0 then T.log("stage left at %d, now %d", n, T.r(0xCB)); done = E("SHIP") and T.r(0xCB) == 6; break end; if T.r(GOAL) & BITS == BITS then done = true; break end
    local X, Y = T.wx(), T.wy(); local x, y = X // 8 | 0, Y // 8 | 0; local d; if DIRS then local yy = math.max(0, Y - 8); local v = DIRS[(yy // 240 | 0) * 8 + (X // 256 | 0) + 1][((yy % 240) // 60 | 0) * 4 + ((X % 256) // 64 | 0) + 1]; if v and v < 14 then dold = v end; d = dold or 2 else d = emu.read(0x3D, wr) end; if d == 255 then none = none + 1 end
    local room = string.format("%d,%d:%s", x // 32, y // 30, d == 255 and "-" or d); if room ~= last then trail[#trail+1] = room; last = room end
    local h = T.r(0x569); if h < h0 then hits = hits + 1 end; if h < 0x15 then T.w(0x569, 0x20); h = 0x20 end; h0 = h
    if n % 240 == 0 then if math.abs(X - ax) + math.abs(Y - ay) < 40 then lost = lost + 1; wig = 50 + rand(40); wh = ({"left+a","right+a","left","right"})[rand(4) + 1] end; ax, ay = X, Y end
    local b; if wig > 0 then wig = wig - 1; b = wh:gsub("%+a", wig % 24 < 14 and "+a" or "")
    else local dx = (d == 1 or d == 2 or d == 3) and 1 or (d == 5 or d == 6 or d == 7) and -1 or 0; local up, dn = d == 7 or d == 0 or d == 1, d == 3 or d == 4 or d == 5; if dx ~= 0 then s = dx end
      local on = ground(x - 1, y + 1) or ground(x, y + 1) or SOL[k(x, y)]; local pipe = k(x, y + 1) == 7 or k(x - 1, y + 1) == 7 or k(x + 1, y + 1) == 7; local air = T.r(0x527) ~= 0
      local function near(f, a, z) for i = a, z do if f(x + s * i) then return true end end return false end
      local block = near(function(c) return wall(c, y - 1) or wall(c, y - 2) or wall(c, y - 3) end, 1, 3); local spike = near(function(c) return k(c, y) == 13 or k(c, y - 1) == 13 end, 1, 4)
      local gap = near(function(c) for j = -1, 4 do if ground(c, y + j) then return false end end return true end, 1, 2); local go = s > 0 and "right" or "left"
      if d == 4 and pipe and not air then b = "down"
      elseif d == 0 and dx == 0 then local p; tube = false; for c = -4, 4 do for j = 3, 14 do if k(x + c, y - j) == 7 and k(x + c + 1, y - j) == 7 and k(x + c + 2, y - j) == 7 and k(x + c + 3, y - j) == 7 then p = p or x + c + 2; tube = true end end end
        b = p and (x < p - 0 and "right" or x > p and "left" or "") or go; if p == nil or math.abs(x - p) < 1 then jump = jump > 0 and jump or 16 end
      else b = go; local function floor(c) for j = 0, 9 do if ground(c, y + j) then return true end end return false end
        local soon = false; for c = 2, 5 do if not floor(x + s * c) then soon = true end end                        -- an edge is near: jump there, not before it
        local edge = not floor(x + s * 1) or not floor(x + s * 2)
        if on and not air and jump == 0 and (block or spike or (up and edge) or (gap and not dn) or (d == 3 or d == 5) and edge and T.wy() // 240 == 5) then jump = 16 end
        if not on and T.s16(0x514, 0x515) > 0 and floor(x) and floor(x - 1) and not floor(x + s * 2) then b = "" end   -- falling, the landing place is below
        if math.abs(X - (ox or 0)) < 1 and math.abs(Y - (oy or 0)) < 1 then same = (same or 0) + 1 else same = 0 end; ox, oy = X, Y; if same > 25 and jump == 0 then jump = 16; same = 0 end
        if air and block and up and n % 10 == 0 then b = s > 0 and "left+a" or "right+a" end end
      if up and on and not air and not pipe and not (d == 0 and tube) then local best, bx; for j = 3, 8 do for c = -11, 11 do local X0 = x + c; if k(X0, y - j) == 15 and k(X0, y - j - 1) ~= 15 and k(X0 - 1, y - j) == 15 and Y - ((y - j) * 8 - 1) <= 60 and (dx == 0 or c * dx > -3) then local q = math.abs(c) + j * 0.5; if not best or q < best then best, bx = q, X0 end end end end
        if bx then target, tn = bx, 70 end end                                                                   -- a ledge that can be reached: jump towards it
      if (tn or 0) > 0 then tn = tn - 1; local w = X - target * 8; b = w < -6 and "right" or w > 6 and "left" or ""; if on and not air and jump == 0 and math.abs(w) < 60 then jump = 18 end; if on and not up then tn = 0 end end
      if jump > 0 then jump = jump - 1; if jump > 1 then b = b == "" and "a" or b.."+a" end end; if n % 16 < 4 then b = b == "" and "b" or b.."+b" end end
    if SEE and math.abs(X - SEE[1]) < 100 and math.abs(Y - SEE[2]) < 60 and wig == 0 then b = X < SEE[1] - 3 and "right" or X > SEE[1] + 3 and "left" or "" end   -- the file is on the screen
    T.hold(b); T.wait(1)
    if T.r(0xFF) ~= 0 and T.r(0x4A0) >= 0x80 then sp = (sp or 0) + 1; if sp % 70 == 0 and sp <= 980 then T.shot(string.format("speech%03d", sp)) end end
    if ART and T.r(0x7F0) < 0xEF and T.r(0x4A0) == 0 and T.r(0xFF) == 0 and T.r(0x7F1) >= 0x58 and T.r(0x7F1) <= 0x5B then local sh = emu.read(0x3C, wr); if T.r(0xA0) & 0x10 == 0 and sh > 0 then for q = 0, 63 do if emu.read(0x580 + q, emu.memType.nesPpuMemory) ~= ART:byte((sh - 1) * 64 + q + 1) then wrong = (wrong or 0) + 1; break end end end end
    if n % 30 == 0 then tr = (tr or "")..string.format(" %d:%d,%d>%s%s", n, x, y, d == 255 and "-" or d, b and ("/"..b) or "") end
    if n % 300 == 0 and E("SHOTS") then T.shot(string.format("f%05d", n)) end end
  T.hold(""); if done or E("PART") then if done then T.wait(200) end; if E("SAVE") then local s = T.mark(); local fh = io.open(E("STATES").."/"..E("SAVE")..".mss", "wb"); fh:write(s); fh:close() end end
  T.hold(""); T.log("%s after %d pictures (%d s); no arrow in %d, hits %d, stuck %d times; at %d,%d (cells %d,%d)", done and "GOAL REACHED" or "goal not reached", n, n // 60, none, hits, lost, T.wx() // 1, T.wy() // 1, T.wx() // 8, T.wy() // 8)
  T.log("speeches: %d pictures; arrow with wrong tiles in %d pictures", sp or 0, wrong or 0)
  T.log("way%s", tr or ""); T.log("room:arrow %s", table.concat(trail, " ")); T.shot("end"); T.check(done, "the goal is reached by following the arrow") end)
