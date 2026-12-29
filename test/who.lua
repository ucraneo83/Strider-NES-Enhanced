-- which of the game own loads go to the arrow tiles $0580-05BF, and for whom
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); T.w(0x48F, 0x80); local n, seen = 0, {}
  local function put(what) return function() local a = T.r(0xEA) + 256 * T.r(0xEB); local d = what == "DAFB" and a or T.r(0xBB) + 256 * T.r(0xBC); if d >= 0x540 and d < 0x5C0 then local k = string.format("%s to %04X from %02X%02X/%02X%02X bank5E %02X B4 %02X", what, d, T.r(0xD3), T.r(0xD2), T.r(0xBA), T.r(0xB9), T.r(0x5E), T.r(0xB4)); if not seen[k] then seen[k] = true; T.log("%d: %s | objects %02X %02X %02X %02X kinds %02X %02X %02X %02X", n, k, T.r(0x200), T.r(0x240), T.r(0x280), T.r(0x2C0), T.r(0x201), T.r(0x241), T.r(0x281), T.r(0x2C1)) end end end end
  T.onexec(0xDAFB, put("DAFB")); T.onexec(0xDBDA, put("DBDA"))
  while n < 1000 do n = n + 1; T.w(0x569, 0x26); local x = T.wx(); if n < 260 then T.hold(x > 388 and "left" or "") elseif n > 700 then T.hold(x < 450 and "right" or x > 460 and "left" or (n % 60 < 20 and "a" or "")) else T.hold(n > 420 and n % 40 < 4 and "a" or "") end; T.wait(1); if T.r(0x48E) & 0x40 ~= 0 then T.log("file 2 at %d", n); break end end end)
