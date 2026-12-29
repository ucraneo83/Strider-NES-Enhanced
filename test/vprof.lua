-- where does the time go while the camera moves up and down at 5 lines a step? Cycles per game frame by routine, frames dropped
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local v, n = 5, 0
  T.onexec(0x8C03, function() if T.r(0x5E) ~= 0xF9 then return end local cy = T.r(0x53E) + 240 * T.r(0x53F); if cy > 960 then v = -5 elseif cy < 640 then v = 5 end
    T.w(0x514, 0); T.w(0x515, os.getenv("STILL") and 0 or v & 255) end)
  T.place(300, 911, 1); T.wait(12); T.hold("right"); T.wait(30); T.log("camera %d,%d", T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F)); local cyc, last, lc = {}, nil, nil; local l0, f0 = T.logic, T.frame
  local t0, sum, mx, cnt, over = nil, 0, 0, 0, 0
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; sum = sum + c; cnt = cnt + 1; if c > mx then mx = c end if c > 29000 then over = over + 1 end end end)
  local line = {}; T.onexec(0xC15E, function() if #line < 400 then local n = 0; for i = 0, 63 do if T.r(0x700 + 4*i) < 0xEF then n = n + 1 end end
    local e = 0; for x = 0, 0xE0, 0x20 do if T.r(0x200 + x) >= 0x80 then e = e + 1 end end
    line[#line+1] = string.format("%d:y%d/%d s%d e%d", T.frame, T.r(0x50B), T.r(0x53E) + 240 * T.r(0x53F), n, e) end end)
  if os.getenv("PROF") then emu.addMemoryCallback(function(a) local c = emu.getState()["cpu.cycleCount"]; if last then cyc[last] = (cyc[last] or 0) + c - lc end
      last = a >= 0xC000 and a or a + (((T.r(0x5E) + 8) & 15) << 16); lc = c end, emu.callbackType.exec, 0x8000, 0xFFFF, emu.cpuType.nes) end
  T.wait(tonumber(os.getenv("N") or 200)); T.log("camera %d,%d", T.r(0x53B) + 256 * T.r(0x53C), T.r(0x53E) + 240 * T.r(0x53F)); T.log("%d pictures, %d game frames (%d dropped); cycles per game frame %d, most %d, over one picture %d", T.frame - f0, T.logic - l0, T.frame - f0 - (T.logic - l0), sum // cnt, mx, over)
  if os.getenv("PROF") then local fh = io.open(T.out.."/prof.txt", "w"); fh:write(T.logic - l0, " 0\n"); for a, c in pairs(cyc) do fh:write(string.format("%d %04X %d\n", a >> 16, a & 0xFFFF, c)) end fh:close() end
  T.log("frame:Strider y/camera y sprites enemies: %s", table.concat(line, " "):sub(1, 2600))
end)
