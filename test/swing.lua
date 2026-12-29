-- the sword animation with the point the game tests (attack counter $0542, box $0550/51)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local pt
  -- taken where the hit test reads it, or at the end of the player's frame
  T.onexec(0x83D8, function() pt = {T.r(0x550), T.r(0x551), T.r(0x542), T.r(0x54B), T.r(0x54F)} end)
  local function go(name, pre, keys)
    T.place(100, 911, 1); T.wait(14); T.hold(pre); T.wait(name == "air" and 14 or 10); T.hold(keys); local t0 = T.logic
    for f = 0, 13 do T.wait(1); if f == 2 then T.hold(pre == "a" and "" or pre) end
      local p = pt; T.log("%s f%02d counter %d point %s player %d,%d head %d", name, f, p[3], (p[1] + p[2] > 0) and string.format("%d,%d", p[1], p[2] - (p[5] == 0 and p[4] or 0)) or "-", T.r(0x508), T.r(0x50B), p[4])
      T.shot(string.format("%s%02d", name, f)) end
    T.hold(""); T.wait(40)
  end
  go("stand", "", "b"); go("duck", "down", "down+b"); go("air", "a", "b")
end)
