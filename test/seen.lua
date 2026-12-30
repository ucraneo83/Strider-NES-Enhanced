-- what the picture chip really shows: of the sprites of Strider, the blade and everything else, how many lines are lost to the limit of
-- 8 sprites on a line, and in how many pictures is Strider not there at all? Same buttons on every ROM; swings standing and ducking
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); local BL = {[0x38]=true,[0x39]=true,[0x3A]=true,[0x3F]=true}; local spr = emu.memType.nesSpriteRam
  local tot, lost, frames, gone, cut, run, longest = {S=0,B=0,E=0}, {S=0,B=0,E=0}, 0, 0, {S=0,B=0,E=0}, {S=0,B=0,E=0}, {S=0,B=0,E=0}
  local rnd = tonumber(os.getenv("SEED") or 777)
  local function look() local cnt, t, l = {}, {S=0,B=0,E=0}, {S=0,B=0,E=0}; local px, py = T.r(0x508), T.r(0x50B)
    for i = 0, 63 do local y, tl, at, x = emu.read(4*i, spr), emu.read(4*i+1, spr), emu.read(4*i+2, spr), emu.read(4*i+3, spr)
      if y < 0xEF then local k = BL[tl] and at & 3 == 1 and "B" or (tl >= 0x0A and tl < 0x8B and tl ~= 0x0C and tl ~= 0x18 and math.abs(x - px) < 34 and y > py - 76 and y < py + 10) and "S" or "E"
        for ln = y + 1, math.min(y + 8, 239) do cnt[ln] = (cnt[ln] or 0) + 1; t[k] = t[k] + 1; if cnt[ln] > 8 then l[k] = l[k] + 1 end end end end
    frames = frames + 1; if t.S == 0 then gone = gone + 1 end
    for k in pairs(t) do tot[k] = tot[k] + t[k]; lost[k] = lost[k] + l[k]; if l[k] > 0 then cut[k] = cut[k] + 1; run[k] = run[k] + 1; longest[k] = math.max(longest[k], run[k]) else run[k] = 0 end end end
  for i = 1, tonumber(os.getenv("LEN") or 60) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64)
    T.hold(({"right","b","right","down","down+b","right+a","b","right"})[((rnd >> 16) % 8) + 1]); for _ = 1, 6 + (rnd >> 20) % 10 do T.wait(1); look() end; T.hold(""); T.wait(1); look() end
  T.log("%d pictures; Strider not there in %d", frames, gone)
  for _, k in ipairs{"S","B","E"} do T.log("%-8s lines lost %d of %d, in %d pictures, at most %d pictures in a row", ({S="Strider",B="blade",E="others"})[k], lost[k], tot[k], cut[k], longest[k]) end
end)
