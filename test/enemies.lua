-- for every enemy on the screen: in how many game frames does it look for the sword, its size class, health
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); T.place(tonumber(os.getenv("PX") or 440), tonumber(os.getenv("PY") or 911), 1); T.wait(12)
  local tests, sword, seen, cls, n, gap, last, maxgap, dmg = {}, {}, {}, {}, 0, {}, {}, {}, {}
  T.onexec(0xE9E1, function() local s = T.r(0xF1); tests[s] = (tests[s] or 0) + 1; maxgap[s] = math.max(maxgap[s] or 0, n - (last[s] or n)); last[s] = n end)
  T.onexec(0xEA24, function() local s = T.r(0xF1); sword[s] = (sword[s] or 0) + 1 end)
  T.onexec(0xC15E, function() n = n + 1
    for s = 0, 0xC0, 0x40 do if T.r(0x200 + s) & 0x80 ~= 0 then seen[s] = (seen[s] or 0) + 1
      local c = T.r(0x21A + s) & 7; cls[s] = cls[s] or {}; local k = string.format("type%02X:c%d:bank%02X", T.r(0x202+s), c, T.r(0x20D+s)); cls[s][k] = (cls[s][k] or 0) + 1 end end end)
  T.hold("right"); T.wait(50); T.hold(""); T.shot("e1"); T.wait(tonumber(os.getenv("N") or 200)); T.shot("e2")
  for s = 0, 0xC0, 0x40 do local l = {}; for k, v in pairs(cls[s] or {}) do l[#l+1] = k.."x"..v end table.sort(l)
    T.log("slot %02X active %3d, looks %3d, sword test %3d, longest gap %d | %s", s, seen[s] or 0, tests[s] or 0, sword[s] or 0, maxgap[s] or 0, table.concat(l, " ")) end
  T.log("health %d", T.r(0x569))
end)
