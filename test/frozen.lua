-- what the player sees while attacking non-stop: pictures in which the sprites were renewed (a copy to $4014) and the longest freeze
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE") or "start"); local cb = T.r(0xCB); local new, gap, maxgap, frz, hist, steps, half = false, 0, 0, 0, {}, 0, 0; local rows = {}
  emu.addMemoryCallback(function() if T.r(0xFD) ~= 0 then half = half + 1 end; new = true end, emu.callbackType.write, 0x4014, 0x4014, emu.cpuType.nes); T.onexec(0xC15E, function() steps = steps + 1 end)
  local px, still, dir, f30, w = 0, 0, "right", 0, 0; local LEN = tonumber(os.getenv("LEN") or 1500); local n, worst30 = 0, 0; local sword = not os.getenv("NOSWORD")
  for i = 1, LEN do if T.r(0xCB) ~= cb then break end; n = i
    if i % 40 == 0 then if math.abs(T.wx() - px) < 6 then still = still + 1 else still = 0 end; px = T.wx(); if still > 3 then dir = dir == "right" and "left" or "right"; still = 0 end end
    local h = dir; if i % 90 < 14 then h = h.."+a" end; if sword and i % 8 < 4 then h = h.."+b" end; T.hold(h); T.w(0x569, 0x14); new = false; T.wait(1)
    if new then if gap > 0 then hist[gap] = (hist[gap] or 0) + 1 end; gap = 0 else gap = gap + 1; frz = frz + 1; f30 = f30 + 1; maxgap = math.max(maxgap, gap) end
    if i % 30 == 0 then if f30 > 2 then rows[#rows+1] = string.format("%d:%d", i, f30) end; worst30 = math.max(worst30, f30); f30 = 0 end end
  local h = {}; for g = 1, 60 do if hist[g] then h[#h+1] = string.format("%d in a row: %d times", g, hist[g]) end end
  T.log("%d pictures, %d steps; sprites not renewed in %d pictures, worst half second %d of 30, longest freeze %d; half-built lists shown %d", n, steps, frz, worst30, maxgap, half); T.log("freezes: %s", table.concat(h, ", ")); T.log("half seconds with 3 or more: %s", table.concat(rows, " ")) end)
