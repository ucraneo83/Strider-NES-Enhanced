-- the robot of rest.lua; game steps per 30 pictures. Logs every half second with fewer than 27 steps: place, sprites, objects, sounds, flash
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE") or "start"); local function p(z) return T.r(z) + 256 * T.r(z+1) end; local cb = T.r(0xCB)
  local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local steps, snd, t0, worst, flash, sprites = 0, {}, nil, 0, 0, 0; local parts, last, cur = {}, nil, {}
  T.onexec(0xC037, function() snd[#snd+1] = string.format("%02X", emu.getState()["cpu.a"]) end); T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() steps = steps + 1; if t0 then worst = math.max(worst, emu.getState()["cpu.cycleCount"] - t0) end; sprites = math.max(sprites, T.r(0xFD)) end)
  local px, still, dir, left, total, low, shots = 0, 0, "right", 0, 0, 0, 0; local rows, hist = {}, {}
  local LEN = tonumber(os.getenv("LEN") or 3600); local n = 0
  for i = 1, LEN do if T.r(0xCB) ~= cb then T.log("stage left at picture %d", i); break end; n = i
    if left == 0 then left = 10 + rand(30); local k = rand(10); if math.abs(T.wx() - px) < 6 then still = still + 1 else still = 0 end; px = T.wx(); if still > 2 then dir = dir == "right" and "left" or "right"; still = 0 end
      T.hold(k < 4 and dir or k < 7 and dir.."+a" or k == 7 and "b" or k == 8 and "down+"..dir or "") end
    left = left - 1; T.w(0x569, 0x14); T.wait(1); if emu.read(0x3F00, emu.memType.nesPpuMemory) ~= 0x0F then flash = flash + 1 end
    if i % 30 == 0 then total = total + steps; hist[steps] = (hist[steps] or 0) + 1; if steps < 27 then low = low + 1 end; if steps < 27 or flash > 0 then local o = {}; for a = 0x200, 0x2E0, 0x20 do if T.r(a) ~= 0 then o[#o+1] = string.format("%02X", T.r(a)) end end
        rows[#rows+1] = string.format("%5d: %2d steps, longest %3dk, sprites %2d, objects %s, camera %d,%d%s, sounds %s", i, steps, worst // 1000, sprites, table.concat(o, " "), p(0x53B), T.r(0x53E) + 240 * T.r(0x53F), flash > 0 and ", FLASH "..flash or "", table.concat(snd, " ")); rows[#rows] = rows[#rows]..string.format(" | Strider at %.0f,%.0f, 5E1 %02X 4A0 %02X", T.wx(), T.wy(), T.r(0x524), T.r(0x4A0)); if shots < 6 then shots = shots + 1; T.shot("lag"..shots) end end
      steps, snd, worst, flash, sprites = 0, {}, 0, 0, 0 end end
  T.log("%d steps in %d pictures (%.1f per second); %d half seconds under 27 steps", total, n, total * 60 / n, low); for i = 1, math.min(#rows, 30) do T.log("%s", rows[i]) end end)
