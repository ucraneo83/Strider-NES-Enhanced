-- goes to a place of a stage by way of the pause menu (the game draws the place itself when the menu closes) and plays there: scenes, items, bosses.
-- a talker is only there while the level ($048B) is below byte 9 of his record - 1.
-- DO: talk = A now and then, fight = sword, go = walk to the figure and talk
-- AT = column,row,x,y of the object; FROM = pixels beside it; PROG = the five progress bytes; DO = keys:pictures ...; a picture every SHOT pictures
local T = dofile(os.getenv("ST").."/lib.lua"); local E = os.getenv
T.run(function() T.start(E("STATE")); T.wait(20); local cb = T.r(0xCB); if E("PROG") then local a = 0x48B; for v in E("PROG"):gmatch("%x%x") do T.w(a, tonumber(v, 16)); a = a + 1 end end
  for a, v in (E("POKE") or ""):gmatch("(%x+)=(%x+)") do T.w(tonumber(a, 16), tonumber(v, 16)) end
  local c, r, x, y = E("AT"):match("(%d+),(%d+),(%d+),(%d+)"); c, r, x, y = tonumber(c), tonumber(r), tonumber(x), tonumber(y); local X = c * 256 + x + tonumber(E("FROM") or -48)
  local cam = math.max(0, math.min(X - 128, 7 * 256)); T.press("select", 4, 170); if T.r(0x4A0) < 0x80 then T.log("no menu") end
  for i, v in ipairs{cam & 255, cam >> 8, 0, 0, r} do T.w(0x4B1 + i, v) end; T.w(0x4BA, X - cam); T.w(0x4BB, y - 1); T.press("select", 4, 170)   -- the menu keeps the place at 04B2-04BB
  -- a figure is created only when the edge of the screen passes its place ($FA23): let the game believe that once
  local done, b, pg = false; T.onexec(0xFA23, function() if not done then done = true; b, pg = T.r(0x53B), T.r(0x53C); T.w(0x53C, c - 1); T.w(0x53B, x + 1); T.w(0x6A, x - 1) end end)
  T.onexec(0xFA6E, function() if b then T.w(0x53B, b); T.w(0x53C, pg); b = nil end end); T.wait(3)
  T.log("stage %d, camera %d,%d Strider %.0f,%.0f, objects %02X %02X %02X %02X kinds %02X %02X %02X %02X", T.r(0xCB), T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F), T.wx(), T.wy(), T.r(0x200), T.r(0x240), T.r(0x280), T.r(0x2C0), T.r(0x201), T.r(0x241), T.r(0x281), T.r(0x2C1)); T.shot("v000")
  local n, sp, snd, last = 0, 0, {}, ""; T.onexec(0xC037, function() snd[#snd+1] = string.format("%02X", emu.getState()["cpu.a"]) end); local every = tonumber(E("SHOT") or 60); local lx, still = 0, 0
  if E("HITS") then local c46, last46 = 0, -1; T.onexec(0xF846, function() c46 = c46 + 1 end)   -- HITS=1: who writes the hit counter of the first figure, and his damage
    emu.addMemoryCallback(function(ad, v) local s = emu.getState(); T.log("hit %d = %02X by %04X, damage %02X, boss steps %d", n, v, s["cpu.pc"], T.r(0x21C), c46) end, emu.callbackType.write, 0x216, 0x216, emu.cpuType.nes)
    emu.addMemoryCallback(function(ad, v) if v ~= T.r(0x21C) then T.log("damage %d = %02X, was %02X, strength %02X", n, v, T.r(0x21C), T.r(0x56A)) end end, emu.callbackType.write, 0x21C, 0x21C, emu.cpuType.nes) end
  for keys, len in E("DO"):gmatch("([%a+]*):(%d+)") do for i = 1, tonumber(len) do n = n + 1; local k = keys; if k == "talk" then k = n % 40 < 4 and "a" or "" elseif k == "fight" then k = n % 8 < 4 and "b" or ""
      elseif k == "go" then local gx = c * 256 + x; if T.wx() == lx then still = still + 1 else still = 0 end; lx = T.wx()   -- to the figure, over what is in the way, until he speaks
        if T.r(0xFF) ~= 0 then k = n % 40 < 4 and "a" or "" elseif math.abs(lx - gx) < 10 then k = "" else k = lx < gx and "right" or "left"; if still > 8 then k = k.."+a"; if still > 30 then still = 0 end end end end; T.hold(k); if E("SET") then local w, a, v = E("SET"):match("(%d+):(%x+)=(%x+)"); if n == tonumber(w) then T.w(tonumber(a, 16), tonumber(v, 16)) end end   -- SET=picture:address=value
      if T.r(0x569) < 0x15 and T.r(0x4A0) == 0 then T.w(0x569, 0x40) end; T.wait(1)
    if T.r(0xFF) ~= 0 then sp = sp + 1 end; if E("LOOK") and n % 15 == 1 and n < 330 then local o = {}; for q = 0, 0x2F do o[#o+1] = string.format("%02X", T.r(0x200 + q)) end
      T.log("%3d %.0f,%.0f FF %02X ED %02X EF %02X E7 %02X 490 %02X 4A0 %02X 4C6 %02X 524 %02X FA %02X A0 %02X 46 %02X 500 %02X 4D7 %02X 498 %02X 47 %02X logic %d | %s", n, T.wx(), T.wy(), T.r(0xFF), T.r(0xED), T.r(0xEF), T.r(0xE7), T.r(0x490), T.r(0x4A0), T.r(0x4C6), T.r(0x524), T.r(0xFA), T.r(0xA0), T.r(0x46), T.r(0x500), T.r(0x4D7), T.r(0x498), T.r(0x47), T.logic, table.concat(o, " ")) end
    if E("PAL") and T.r(0x4A0) == 0 then local s = ""; for q = 0, 15 do s = s..string.format("%02X", emu.read(q, emu.memType.nesPaletteRam)) end   -- PAL=1: every change of the background's colours
      if s ~= last then T.log("pal %d %s level %d energy %02X, hit %02X %02X, his energy %02X %02X", n, s, T.r(0x48B), T.r(0x569), T.r(0x216), T.r(0x256), T.r(0x217), T.r(0x257)); last = s; if s:sub(1, 2) ~= "0F" then T.shot(string.format("f%04d", n)) end end end
    if n % every == 0 then T.shot(string.format("v%04d", n)) end end end
  T.log("speech in %d of %d pictures; progress %02X %02X %02X %02X %02X; stage %d at %.0f,%.0f", sp, n, T.r(0x48B), T.r(0x48C), T.r(0x48D), T.r(0x48E), T.r(0x48F), T.r(0xCB), T.wx(), T.wy()); T.log("sounds %s", table.concat(snd, " ")) end)
