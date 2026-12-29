-- profile of only those game steps that need more than a picture. With OVERCLOCK, buttons as in fair.lua
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); if not os.getenv("STATE") then T.place(300, 911, 1) end; T.wait(12); T.hold("right"); T.wait(30)
  if os.getenv("VERT") then local v = 5; T.onexec(0x8C03, function() if T.r(0x5E) ~= 0xF9 then return end local cy = T.r(0x53E) + 240 * T.r(0x53F); if cy > 960 then v = -5 elseif cy < 640 then v = 5 end; T.w(0x514, 0); T.w(0x515, v & 255) end) end
  local cyc, cur, last, lc, t0, n, info = {}, {}, nil, nil, nil, 0, {}
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"]; cur = {}; last = nil end)
  T.onexec(0xC15E, function() if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; if c > 29000 then n = n + 1; for a, k in pairs(cur) do cyc[a] = (cyc[a] or 0) + k end
      local s, e = 0, 0; for i = 0, 63 do if T.r(0x700 + 4*i) < 0xEF then s = s + 1 end end; for x = 0, 0xE0, 0x20 do if T.r(0x200 + x) >= 0x80 then e = e + 1 end end; info[#info+1] = string.format("%d:%d s%d e%d ev%02X", T.frame, c, s, e, T.r(0xD6)) end end; t0 = nil end)
  local want = {}; for x in (os.getenv("AT") or ""):gmatch("%d+") do want[tonumber(x)] = true end
  local function prof(a) if not t0 then return end local c = emu.getState()["cpu.cycleCount"]; if last then cur[last] = (cur[last] or 0) + c - lc end
      last = a >= 0xC000 and a or a + (((T.r(0x5E) + 8) & 15) << 16); lc = c end
  local ref
  local rnd = tonumber(os.getenv("SEED") or 0)
  for i = 1, tonumber(os.getenv("N") or 200) do if rnd > 0 and i % 9 == 0 then rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; T.w(0x569, 0x64); T.hold(({"right+a","right","up+right+a","right+b","left","left+a","left+up+a","b"})[((rnd >> 16) % 8) + 1]) end
    local f = T.frame + 1; if (want[f] or want[f + 1]) and not ref then ref = emu.addMemoryCallback(prof, emu.callbackType.exec, 0x8000, 0xFFFF, emu.cpuType.nes) end
    T.wait(1); if ref and not want[T.frame] and not want[T.frame + 1] and not want[T.frame - 1] then emu.removeMemoryCallback(ref, emu.callbackType.exec, 0x8000, 0xFFFF, emu.cpuType.nes); ref = nil end end
  T.log("%d heavy steps: %s", n, table.concat(info, " "):sub(1, 900)); local fh = io.open(T.out.."/prof.txt", "w"); fh:write(math.max(n, 1), " 0\n"); for a, c in pairs(cyc) do fh:write(string.format("%d %04X %d\n", a >> 16, a & 0xFFFF, c)) end fh:close()
end)
