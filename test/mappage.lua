-- Enhanced Plus: the map page in the real game. STG = start state (as stage.lua saves them). Compares the stage after menu + map with
-- the stage after the menu alone, and the menu before and after the map
local T = dofile(os.getenv("ST").."/lib.lua"); local wr = emu.memType.nesSaveRam; local name = os.getenv("STG") or "start"
local function shotdata() return emu.getScreenBuffer() end
local function diff(a, b) local n = 0 for i = 1, #a do if a[i] ~= b[i] then n = n + 1 end end return n end
local function vram(lo, hi) local t = {} for a = lo, hi do t[#t+1] = emu.read(a, emu.memType.nesPpuMemory) end return t end
T.run(function()
  T.start(name); T.wr = function(a, v) emu.write(a, v, wr) end
  T.log("stage %d saving %d", T.r(0xCB), T.r(0x4FC))
  if T.r(0x4FC) == 0 then T.w(0x4FC, 1) end                        -- the states start stages directly; a slot is in use
  T.hold(os.getenv("GO") or "right"); T.wait(150); T.hold(""); T.wait(60)
  for _ = 1, 40 do if T.r(0xFF) ~= 0 or T.r(0x4A0) ~= 0 then T.press("a", 4, 26) end end; T.wait(30)      -- a conversation
  local n = 0; for a = 0x80, 0x16F do local v = emu.read(a, wr); if v ~= 0 and v ~= 0x4D then n = n + 1 end end T.log("rows with visited rooms: %d", n); T.check(n > 0, "rooms are noted while walking")
  if os.getenv("ALL") then local b = emu.read(0x3B, wr); for i = 0, (emu.read(0x36, wr) == 7 and 8 or 7) do T.wr(0x80 + b + i, 0xFF) end end
  local s = T.mark()
  local function menu() for _ = 1, 6 do T.press("select", 4, 170); if T.r(0x4A0) == 0xC0 then return end end end      -- not while he is hit
  menu(); T.press("select", 4, 170); T.wait(60); local plain, ptiles, pnt = shotdata(), vram(0x1000, 0x1FFF), vram(0x2000, 0x27FF); local px, py = T.wx(), T.wy()
  T.back(s); menu(); T.shot("1-menu"); local m1 = vram(0x2000, 0x23FF)
  T.hold("start"); T.wait(4); T.hold(""); local f = T.frame - 4; T.check(T.till(function() return T.r(0x46) == 0x1E and emu.read(0x2000, emu.memType.nesPpuMemory) == 0xA0 end, 400), "the map opens"); T.log("map after %d pictures", T.frame - f)
  T.wait(20); while (T.r(0x4B) & 0x1F) ~= 4 do T.wait(1) end; T.shot("2-map")
  T.press("start", 4, 170); T.shot("3-menu-again"); local d = diff(m1, vram(0x2000, 0x23FF)); T.check(d == 0, "the menu is the same again (%d cells differ)", d)
  T.press("select", 4, 170); T.wait(60); T.shot("4-stage")
  T.check(diff(ptiles, vram(0x1000, 0x1FFF)) == 0, "the stage's tiles are back"); T.check(diff(pnt, vram(0x2000, 0x27FF)) == 0, "the stage's screen is back")
  T.check(math.abs(T.wx() - px) < 2 and math.abs(T.wy() - py) < 2, "Strider is where he was"); T.log("position %.0f,%.0f, with the menu alone %.0f,%.0f", T.wx(), T.wy(), px, py); T.log("pictures differ in %d pixels (enemies move)", diff(plain, shotdata()))
  T.hold("left"); T.wait(120); T.hold(""); T.shot("5-goes-on"); T.check(T.r(0x4A0) == 0, "the game goes on")
end)
