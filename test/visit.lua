-- goes to a place of a stage by way of the pause menu (the game draws the place itself when the menu closes) and plays there: scenes, items, bosses.
-- AT = column,row,x,y of the object; FROM = pixels beside it; PROG = the five progress bytes; DO = keys:pictures ...; a picture every SHOT pictures
local T = dofile(os.getenv("ST").."/lib.lua"); local E = os.getenv
T.run(function() T.start(E("STATE")); T.wait(20); local cb = T.r(0xCB); if E("PROG") then local a = 0x48B; for v in E("PROG"):gmatch("%x%x") do T.w(a, tonumber(v, 16)); a = a + 1 end end
  local c, r, x, y = E("AT"):match("(%d+),(%d+),(%d+),(%d+)"); c, r, x, y = tonumber(c), tonumber(r), tonumber(x), tonumber(y); local X = c * 256 + x + tonumber(E("FROM") or -48)
  local cam = math.max(0, math.min(X - 128, 7 * 256)); T.press("select", 4, 170); if T.r(0x4A0) < 0x80 then T.log("no menu") end
  T.w(0x53A, 0); T.w(0x53B, cam & 255); T.w(0x53C, cam >> 8); T.w(0x53D, 0); T.w(0x53E, 0); T.w(0x53F, r); T.w(0x508, X - cam); T.w(0x50B, y - 1); T.press("select", 4, 170)
  T.log("stage %d, camera %d,%d Strider %.0f,%.0f, objects %02X %02X %02X %02X kinds %02X %02X %02X %02X", T.r(0xCB), T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F), T.wx(), T.wy(), T.r(0x200), T.r(0x240), T.r(0x280), T.r(0x2C0), T.r(0x201), T.r(0x241), T.r(0x281), T.r(0x2C1)); T.shot("v000")
  local n, sp, snd, last = 0, 0, {}, ""; T.onexec(0xC037, function() snd[#snd+1] = string.format("%02X", emu.getState()["cpu.a"]) end); local every = tonumber(E("SHOT") or 60)
  for keys, len in E("DO"):gmatch("([%a+]*):(%d+)") do for i = 1, tonumber(len) do n = n + 1; local k = keys; if k == "talk" then k = n % 40 < 4 and "a" or "" elseif k == "fight" then k = n % 8 < 4 and "b" or "" end; T.hold(k); if T.r(0x569) < 0x15 and T.r(0x4A0) == 0 then T.w(0x569, 0x40) end; T.wait(1)
    if T.r(0xFF) ~= 0 then sp = sp + 1 end; if n % every == 0 then T.shot(string.format("v%04d", n)) end end end
  T.log("speech in %d of %d pictures; progress %02X %02X %02X %02X %02X; stage %d at %.0f,%.0f", sp, n, T.r(0x48B), T.r(0x48C), T.r(0x48D), T.r(0x48E), T.r(0x48F), T.r(0xCB), T.wx(), T.wy()); T.log("sounds %s", table.concat(snd, " ")) end)
