-- run with OVERCLOCK so that no picture is dropped: then two ROMs with the same behaviour go through exactly the same game steps.
-- Cycles of every step, and how many would not fit into a picture (29,780 cycles)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); if not os.getenv("STATE") then T.place(tonumber(os.getenv("PX") or 300), 911, 1) end; T.wait(12); T.hold("right"); T.wait(30); local v = 5
  if os.getenv("VERT") then T.onexec(0x8C03, function() if T.r(0x5E) ~= 0xF9 then return end local cy = T.r(0x53E) + 240 * T.r(0x53F); if cy > 960 then v = -5 elseif cy < 640 then v = 5 end; T.w(0x514, 0); T.w(0x515, v & 255) end) end
  local t0, list, sum, over, mx, h = nil, {}, 0, 0, 0, 0
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; list[#list+1] = c; sum = sum + c; if c > 29780 then over = over + 1 end; if c > mx then mx = c end
    for a = 0x508, 0x50B do h = (h * 31 + T.r(a)) & 0xFFFFFFF end; h = (h * 31 + T.r(0x53B)) & 0xFFFFFFF; h = (h * 31 + T.r(0x53E)) & 0xFFFFFFF; h = (h * 31 + T.r(0xF4)) & 0xFFFFFFF end end)
  local steps = {}; T.onexec(0xC15E, function() steps[#steps+1] = T.frame end)
  local l0, f0 = T.logic, T.frame; local rnd = tonumber(os.getenv("SEED") or 0)
  for i = 1, tonumber(os.getenv("N") or 200) do if rnd > 0 and i % 9 == 0 then rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.hold((os.getenv("STATE") and {"right+a","right","up+right+a","right+b","left","left+a","left+up+a","b"} or {"right+a","right","right+b","left","right+a","b","down+b","right"})[((rnd >> 16) % 8) + 1]) end; T.wait(1) end
  T.log("%d pictures, %d game steps; average %d cycles, most %d; steps longer than a picture: %d; same-path code %07X", T.frame - f0, T.logic - l0, sum // #list, mx, over, h)
  local d, gaps = {}, {}; for i = 2, #steps do local g = steps[i] - steps[i-1]; d[g] = (d[g] or 0) + 1; if g > 1 then gaps[#gaps+1] = steps[i-1].."+"..g end end
  local z = {}; for g, n in pairs(d) do z[#z+1] = g..":"..n end; T.log("steps with pictures between them: %s; gaps %s; health %d, A0=%02X, 0500=%02X", table.concat(z, " "), table.concat(gaps, " "):sub(1, 300), T.r(0x569), T.r(0xA0), T.r(0x500)); T.shot("end")
end)
