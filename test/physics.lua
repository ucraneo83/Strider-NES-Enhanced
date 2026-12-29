-- Movement and collision measurements. SET picks one group so groups can run side by side:
--   walls | ceil | slope | tri
-- Prints numbers only; test/compare.py judges them.
local T = dofile(os.getenv("ST").."/lib.lua")
local set = os.getenv("SET") or "walls"
local W = { L = {edge=96, floor=1679, away="right", to="left", face=2, s=-1}, R = {edge=160, floor=1871, away="left", to="right", face=1, s=1} }
local function settle(x, y, face) T.back(T.base); T.place(x, y, face, nil, y == 1871 and 111 or nil); T.wait(12) end
local function run(plan, n, fn)      -- plan[f] = buttons from frame f on
  for f = 0, n do if plan[f] then T.hold(plan[f]) end T.wait(1); fn(f) end
  T.hold("")
end
T.run(function()
  T.start(); T.base = T.mark()
  if set == "walls" then for _, side in ipairs{"L","R"} do
    local w = W[side]; local x0 = w.edge - w.s * 36
    -- 1. running jump into the wall
    settle(x0, w.floor, w.face); local y0, top, air, gap, hang, ly = T.wy(), 1e9, 0, 99, 0, nil
    run({[0]=w.to, [1]=w.to.."+a", [5]=w.to}, 60, function(f)
      local y = T.wy(); top = math.min(top, y); gap = math.min(gap, (w.edge - T.wx()) * w.s)
      if y < y0 - 1 then air = air + 1; if ly == y then hang = hang + 1 end end ly = y end)
    T.log("%s jump into wall: rise %.1f air %d hang %d closest %.1f", side, y0 - top, air, hang, gap)
    -- 2. walk into the wall and keep pushing
    settle(x0, w.floor, w.face); local lo, hi, moves, lx = 99, -99, 0, nil
    run({[0]=w.to}, 90, function(f) if f > 40 then local g = (w.edge - T.wx()) * w.s; lo = math.min(lo, g); hi = math.max(hi, g); if lx and lx ~= g then moves = moves + 1 end lx = g end end)
    T.log("%s push: gap %.1f..%.1f moves %d", side, lo, hi, moves)
    -- 3. jump while pressed against the wall, still pushing / letting go
    for _, how in ipairs{"push", "neutral"} do
      settle(x0, w.floor, w.face); T.hold(w.to); T.wait(50); T.hold(""); if how == "neutral" then T.wait(5) end
      local y0, top = T.wy(), 1e9; local d = how == "push" and w.to or ""
      run({[0]=d.."+a", [4]=d}, 50, function() top = math.min(top, T.wy()) end)
      T.log("%s jump at wall (%s): rise %.1f", side, how, y0 - top)
    end
    -- 4. plain jumps away from everything
    settle(w.edge - w.s * 60, w.floor, w.face); local y0, top, air = T.wy(), 1e9, 0
    run({[0]="a", [4]=""}, 60, function() top = math.min(top, T.wy()); if T.wy() < y0 - 1 then air = air + 1 end end)
    T.log("%s free jump: rise %.1f air %d", side, y0 - top, air)
  end end
  if set == "ceil" then                                         -- 64 px corridor, floor y 1424
    for _, m in ipairs{"", "right", "left"} do
      settle(150, 1423, m == "left" and 2 or 1); local y0, top, air, hang, ly = T.wy(), 1e9, 0, 0, nil; local x0 = T.wx()
      run({[0]=m.."+a", [4]=m}, 60, function() local y = T.wy(); top = math.min(top, y)
        if y < y0 - 1 then air = air + 1; if y == ly then hang = hang + 1 end end ly = y end)
      T.log("ceiling jump (%s): rise %.1f air %d still %d dx %.1f", m == "" and "still" or m, y0 - top, air, hang, T.wx() - x0)
    end
    for _, early in ipairs{0, 1, 2, 3, 4, 5, 6, 8} do           -- A pressed `early` frames before touching down
      settle(1500, 911 - 0, 1); settle(100, 911, 1); local land, n
      T.hold("a"); T.wait(4); T.hold(""); local y0 = 911
      for f = 5, 80 do T.wait(1); if T.r(0x527) == 0 then land = f break end end
      settle(100, 911, 1); T.hold("a"); T.wait(4); T.hold(""); T.wait(land - 4 - early); T.hold("a")
      local got = false; for f = 1, 12 + early do T.wait(1); if T.r(0x527) >= 0x28 then got = true end end
      T.log("A %d frames before landing: %s", early, got and "jumps" or "ignored")
    end
  end
  if set == "slope" then
    for _, c in ipairs{{"up right", 740, 911, "right", 1}, {"down right", 850, 847, "right", 1}, {"up left", 985, 911, "left", 2}, {"down left", 870, 847, "left", 2}} do
      settle(c[2], c[3], c[5]); local ly, lx, big, back, jit, dir, miny, maxy = nil, nil, 0, 0, 0, 0, 1e9, 0
      run({[0]=c[4]}, 75, function(f)
        local x, y = T.wx(), math.floor(T.wy()); miny = math.min(miny, y); maxy = math.max(maxy, y)
        if ly then local dy = y - ly; big = math.max(big, math.abs(dy)); if dy ~= 0 then local s = dy > 0 and 1 or -1; if dir ~= 0 and s ~= dir then jit = jit + 1 end dir = s end end
        ly, lx = y, x end)
      T.log("slope %s: x %.1f y %.1f..%.1f largest step %d px, reversals %d, ends on the %s", c[1], T.wx(), miny, maxy, big, jit, T.r(0x527) == 0 and "ground" or "air")
    end
  end
  if set == "tri" then local side = os.getenv("SIDE") or "L"; local w = W[side]
    settle(w.edge - w.s * 36, w.floor, w.face); local s = T.mark(); local wins = 0
    for _, t in ipairs(({A={14, 17}, B={20, 24}})[os.getenv("HALF") or "A"]) do local row = ""
      for k = -6, 8 do T.back(s); T.hold(w.to); T.wait(1); T.hold(w.to.."+a"); T.wait(3); local ok = false
        for f = 4, t + math.max(k, 0) + 7 do local d = f < t and w.to or w.away
          T.hold((f >= t + k and f < t + k + 3) and d.."+a" or d); T.wait(1)
          if f >= t + k and T.r(0x527) >= 0x2A and T.r(0x528) == 3 then ok = true end end
        row = row .. (ok and "O" or "."); if ok then wins = wins + 1 end end
      T.log("%s tri turn %d, A -6..+8: %s", side, t, row) end
    T.log("%s tri total %d of 30", side, wins)
  end
end)
