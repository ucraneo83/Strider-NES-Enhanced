-- free trace: PX PY FACE SY PLAN="0:right,4:right+a" N FROM
local T = dofile(os.getenv("ST").."/lib.lua"); local E = os.getenv
T.run(function()
  T.start(); local plan = {}; for f, b in (E("PLAN") or ""):gmatch("(%d+):([%w+]*)") do plan[tonumber(f)] = b end
  T.place(tonumber(E("PX")), tonumber(E("PY")), tonumber(E("FACE") or 1), nil, tonumber(E("SY") or 160)); T.wait(12)
  local why = {}
  for _, a in ipairs{0x8EAF,0x8F26,0x8F59,0x9019,0x93C0,0x942D,0x97E1,0x98FB,0x8F89,0x940E,0x9A44,0xA22D,0x8F37,0x8DA8+2,0x9074,0x8E06,0x8DEB,0x8E24,0x8D8B,0x80 and 0x8D1C,0x8628+7,0x86AE,0x8883} do
    T.onexec(a, function() if a ~= 0x9A44 then why[#why+1] = string.format("%04X", a) end end) end
  for f = 0, tonumber(E("N") or 40) do if plan[f] then T.hold(plan[f]) end; why = {}; T.wait(1)
    if f >= tonumber(E("FROM") or 0) then T.log("%2d %7.2f %7.2f f%d jt%02X mom %02X/%02X feet %X/%X head %X side %X 50D %X 52 %02X | %s", f, T.wx(), T.wy(), T.r(0x51B), T.r(0x527), T.r(0x540), T.r(0x541), T.r(0x55E), T.r(0x54C), T.r(0x553), T.r(0x55A), T.r(0x50D), T.r(0x552), table.concat(why, " ")) end end
end)
