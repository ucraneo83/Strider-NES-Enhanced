-- one swing at a standing gunner from many distances and moments: does it do damage?
local T = dofile(os.getenv("ST").."/lib.lua")
local CLASS = tonumber(os.getenv("CLASS"))
T.run(function()
  T.start("gunner"); T.hold(""); T.wait(60)
  -- the gunner is the object standing on the floor
  local slot; for s = 0, 0xC0, 0x40 do if T.r(0x200+s) & 0x80 ~= 0 and math.abs(T.r(0x20B+s) + 240 * T.r(0x20C+s) - 911) < 6 then slot = s end end
  local ex = T.r(0x208+slot) + 256 * T.r(0x209+slot); local ey = T.r(0x20B+slot) + 240 * T.r(0x20C+slot)
  T.log("slot %02X", slot); T.log("gunner at %d,%d class %d bank %02X counter %d", ex, ey, T.r(0x21A+slot) & 7, T.r(0x20D+slot), T.r(0x21C+slot))
  local got, looks = false, 0
  T.onexec(0xEA97, function() if T.r(0xF1) == slot then got = (got or 0) + 1 end end)      -- the game accepts a hit
  T.onexec(0xEA6D, function() if T.r(0xF1) == slot then looks = looks + 1 end end) -- the sword point is compared
  T.onexec(0xC15E, function() T.w(0x563, 3) end)    -- just hurt: enemies cannot knock him about during a trial
  local s = T.mark(); local total, won = 0, 0
  for _, st in ipairs{"stand", "duck", "air"} do
    for _, d in ipairs{8, 20, 32, 40, 48, 56} do local row = ""
      for ph = 0, 2, 2 do
        T.back(s); T.w(0x569, 0x64)
        -- flat ground, camera lined up with the floor; the enemy is moved to distance d
        T.place(700, st == "air" and 911 - 44 + ph * 7 or 911, 1, nil, st == "air" and 147 + ph * 7 or 191); T.w(0x563, 3); local x = 700 + d; T.w(0x208+slot, x & 255); T.w(0x209+slot, x >> 8); T.w(0x20B+slot, 192); T.w(0x20C+slot, 3)
        if CLASS then T.w(0x21A+slot, (T.r(0x21A+slot) & 0xF8) | CLASS) end
        for a = 0x512, 0x515 do T.w(a, 0) end; T.w(0x527, 0); T.w(0x540, 0); T.w(0x541, 0); T.w(0x4D9, 0); T.w(0x490, 0)
        local keep = st == "duck" and "down" or ""
        T.hold(keep); if st ~= "air" then T.wait(4 + ph) end      -- air: falling from 44 or 30 px
        local c0 = T.r(0x21C+slot); T.hold(st == "duck" and "down+b" or "b"); local hit = false; got = false; local l0 = looks
        for f = 1, 14 do T.wait(1); if f == 2 then T.hold(keep) end
          if got and not hit then hit = f end end
        row = row .. (hit and (got > 1 and "D" or "X")..string.format("%X ", hit) or ".  "); total = total + 1; if hit then won = won + 1 end
        if ph == 0 and d == 36 then T.shot(st) end
      end
      T.log("%-5s distance %2d  %s", st, d, row) end end
  T.log("hits %d of %d", won, total)
end)
