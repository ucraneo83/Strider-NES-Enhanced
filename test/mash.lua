-- advancing while attacking non-stop, as the user plays. Steps per 30 pictures, the longest step, what it was made of, sounds; a second part without the sword shows whether it stays slow
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE") or "start"); local function p(z) return T.r(z) + 256 * T.r(z+1) end; local cb = T.r(0xCB)
  local steps, t0, worst, over, sum, snd, sprites, base = 0, nil, 0, 0, 0, 0, 0, nil; local rows, tot, n, low = {}, 0, 0, 0
  T.onexec(0xC037, function() snd = snd + 1 end); T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() steps = steps + 1; if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; worst = math.max(worst, c); sum = sum + c; if c > 29780 then over = over + 1 end end
    local k = 0; for s = 0, 252, 4 do if T.r(0x700 + s) < 0xEF then k = k + 1 end end; sprites = math.max(sprites, k) end)
  local px, still, dir = 0, 0, "right"; local LEN = tonumber(os.getenv("LEN") or 2400)
  for i = 1, LEN do if T.r(0xCB) ~= cb then T.log("stage left at %d", i); break end; n = i; local sword = i < LEN * 0.7
    if i % 40 == 0 then if math.abs(T.wx() - px) < 6 then still = still + 1 else still = 0 end; px = T.wx(); if still > 3 then dir = dir == "right" and "left" or "right"; still = 0 end end
    local h = dir; if i % 90 < 14 then h = h.."+a" end; if sword and i % 8 < 4 then h = h.."+b" end; if i % 200 > 185 then h = "down" end
    T.hold(h); T.w(0x569, 0x14); T.wait(1)
    if i % 30 == 0 then tot = tot + steps; if over > 0 or steps < 29 then low = low + 1; rows[#rows+1] = string.format("%5d %s %2d steps, %2d too long, longest %3dk, mean %2dk, sprites %2d, sounds %d, camera %d,%d Strider %d,%d", i, sword and "sword" or "     ", steps, over, worst // 1000, sum // math.max(steps, 1) // 1000, sprites, snd, p(0x53B), T.r(0x53E) + 240 * T.r(0x53F), T.wx() // 1 | 0, T.wy() // 1 | 0) end; steps, worst, over, sum, snd, sprites = 0, 0, 0, 0, 0, 0 end end
  T.log("%d steps in %d pictures (%.1f per second); %d half seconds with steps that are too long", tot, n, tot * 60 / (n // 30 * 30), low); for i = 1, math.min(#rows, 45) do T.log("%s", rows[i]) end end)
