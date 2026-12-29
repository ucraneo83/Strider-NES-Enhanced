local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); local n, same, prev, who, steps = 0, 0, nil, {}, 0
  T.onexec(0xC15E, function() steps = steps + 1 end)
  T.onexec(0xC12D, function() local s = emu.getState(); local a = s["cpu.a"]; n = n + 1; local sp = s["cpu.sp"]; local ret = T.r(0x100 + ((sp + 1) & 255)) + 256 * T.r(0x100 + ((sp + 2) & 255)); local k = string.format("%04X", ret - 2); who[k] = who[k] or {0, 0}; who[k][1] = who[k][1] + 1
    if a == prev then same = same + 1; who[k][2] = who[k][2] + 1 end; prev = a end)
  for i = 1, tonumber(os.getenv("N") or 1000) do T.w(0x569, 0x64); T.hold(i % 50 < 8 and "right+a" or i % 50 < 14 and "right+b" or "right"); T.wait(1) end
  T.log("%d switches in %d steps (%.1f a step), %d to the bank that is already there (%d in 100)", n, steps, n / steps, same, 100 * same // n)
  local l = {}; for k, v in pairs(who) do l[#l+1] = {k, v[1], v[2]} end; table.sort(l, function(a, b) return a[2] > b[2] end); for i = 1, math.min(14, #l) do T.log("  from %s: %.1f a step, same %.1f", l[i][1], l[i][2] / steps, l[i][3] / steps) end end)
