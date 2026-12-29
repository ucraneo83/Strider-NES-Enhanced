-- stays near the thundercloud: walks to and fro between two places, logs slow steps with the state of the sound and the flash
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start("start"); local t0, snd, list = nil, {}, {}; local ns, slow, tot, worst = 0, 0, 0, 0; local function p(z) return T.r(z) + 256 * T.r(z+1) end
  T.onexec(0xC037, function() snd[#snd+1] = string.format("%02X", emu.getState()["cpu.a"]) end); local mark = 0; local part = {}
  T.onexec(0xC174, function() if t0 then part.s = emu.getState()["cpu.cycleCount"] - t0 end end)
  T.onexec(0xC15E, function() local c = emu.getState()["cpu.cycleCount"]; if t0 then local d = c - t0; ns = ns + 1; tot = tot + d; worst = math.max(worst, d)
      if d > 27000 or #snd > 0 then if d > 29780 then slow = slow + 1 end; list[#list+1] = string.format("%d: step %dk, of this sound %d; cam %d snd %s", T.frame, d // 1000, part.s or 0, p(0x53B), table.concat(snd, " ")) end; snd = {} end end)
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  local f0, flash, last = T.frame, 0, nil; local dir = "right"; FL = {}
  for i = 1, tonumber(os.getenv("LEN") or 900) do local x = p(0x53B) + T.r(0x508); if x > 420 then dir = "left" elseif x < 200 then dir = "right" end
    T.hold(i % 70 < 12 and dir.."+a" or i % 37 == 20 and dir.."+b" or dir); T.w(0x569, 0x14); T.wait(1)
    local bg = emu.read(0x3F00, emu.memType.nesPpuMemory); if bg ~= last then if bg ~= 0x0F then flash = flash + 1; FL[#FL+1] = T.frame; if flash < 3 then T.shot("flash"..flash) end end; last = bg end end
  local keep = {}; for _, q in ipairs(list) do local fr = tonumber(q:match("^(%d+)")); for _, z in ipairs(FL) do if fr >= z - 12 and fr <= z + 45 then keep[#keep+1] = q; break end end end; list = keep
  T.log("%d steps in %d pictures, %d slow, worst %d, mean %d", ns, T.frame - f0, slow, worst, tot // ns); for i = 1, math.min(#list, 60) do T.log("  %s", list[i]) end end)
