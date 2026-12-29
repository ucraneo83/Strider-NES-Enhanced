-- walking right across screens: game frames in which the player does not move although nothing blocks him,
-- dropped frames, and the frames that cost more than one screen
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); T.place(tonumber(os.getenv("PX") or 300), 911, 1); T.wait(12); T.hold("right"); T.wait(30)
  local lx, n, st, gaps, last, cost, t0 = nil, 0, 0, {}, 0, {}, nil
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  local busy, skipped = 0, 0
  T.onexec(0x8BB8, function() skipped = skipped + 1 end); T.onexec(0x83BD, function() busy = busy + 1 end)
  T.onexec(0xC15E, function() local x = T.r(0x508) + T.r(0x53B) + 256 * T.r(0x53C) + T.r(0x53A) / 256 + T.r(0x507) / 256
    n = n + 1; if t0 then local c = emu.getState()["cpu.cycleCount"] - t0; if c > 29000 then cost[#cost+1] = c end end
    if lx and x == lx then st = st + 1; gaps[#gaps+1] = n - last; last = n end lx = x end)
  local l0, f0, x0 = T.logic, T.frame, T.wx(); T.wait(150)
  T.log("150 frames: %d game frames, moved %.0f px, %d without movement (every %s), move skipped at $8BB6 %d, whole frame skipped at $83BD %d, over budget: %s",
    T.logic - l0, T.wx() - x0, st, table.concat(gaps, ","), skipped, busy, table.concat(cost, " "))
end)
