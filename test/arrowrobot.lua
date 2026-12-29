-- a robot in Kazakh: is the arrow there, does it agree with the tables, do Strider and the display keep their tiles, how many steps are lost
local T = dofile(os.getenv("ST").."/lib.lua"); local wr, ppu = emu.memType.nesSaveRam, emu.memType.nesPpuMemory; local function W(a) return emu.read(a - 0x6000, wr) end
T.run(function() T.start("start"); T.wait(40); local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local ref = {}; for a = 0, 0xAF do ref[a] = emu.read(a, ppu) end; local steps, seen, gone, turn, last, dmg, rooms, nr = 0, 0, 0, 0, nil, 0, {}, 0; T.onexec(0xC15E, function() steps = steps + 1 end)
  local px, still, dir, left, n, shots = 0, 0, "right", 0, 0, 0
  for i = 1, tonumber(os.getenv("LEN") or 2700) do if T.r(0xCB) ~= 0 then T.log("stage left at %d", i); break end; n = i
    if left == 0 then left = 10 + rand(30); local k = rand(10); if math.abs(T.wx() - px) < 6 then still = still + 1 else still = 0 end; px = T.wx(); if still > 2 then dir = dir == "right" and "left" or "right"; still = 0 end; T.hold(k < 4 and dir or k < 7 and dir.."+a" or k == 7 and "b" or k == 8 and "down+"..dir or "") end
    left = left - 1; T.w(0x569, 0x14); T.wait(1); if T.r(0x7F0) < 0xF0 then seen = seen + 1 else gone = gone + 1 end; local d = W(0x603D); if d ~= last then turn = turn + 1; last = d end
    local k = W(0x6037) * 8 + W(0x6038); if not rooms[k] then rooms[k] = true; nr = nr + 1; if shots < 9 then shots = shots + 1; T.wait(12); T.shot(string.format("r%02d", shots)); T.log("room %d,%d: direction %d", k % 8, k // 8, W(0x603D)) end end
    if i % 60 == 0 and T.r(0x46) & 8 ~= 0 then for a = 0, 0xAF do if emu.read(a, ppu) ~= ref[a] then dmg = dmg + 1; break end end end end
  T.log("%d steps in %d pictures; arrow shown %d, missing %d, turned %d times, %d rooms; digits damaged %d times", steps, n, seen, gone, turn, nr, dmg); T.check(dmg == 0, "the display keeps its tiles") end)
