-- cycles per instruction address (bank:addr), summed over a played stretch; tools/prof.py adds them up
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); if os.getenv("PX") then T.place(tonumber(os.getenv("PX")), tonumber(os.getenv("PY")), 1); T.wait(12) end
  T.hold(os.getenv("KEYS") or "right"); T.wait(tonumber(os.getenv("SKIP") or 10))
  T.shot("at")
  local cyc, last, lc, l0 = {}, nil, nil, T.logic
  local ref = emu.addMemoryCallback(function(a)
    local c = emu.getState()["cpu.cycleCount"]
    if last then cyc[last] = (cyc[last] or 0) + c - lc end
    last = a >= 0xC000 and a or a + (((T.r(0x5E) + 8) & 15) << 16); lc = c
  end, emu.callbackType.exec, 0x8000, 0xFFFF, emu.cpuType.nes)
  local n = tonumber(os.getenv("N") or 40); T.wait(n)
  emu.removeMemoryCallback(ref, emu.callbackType.exec, 0x8000, 0xFFFF, emu.cpuType.nes)
  local fh = io.open(T.out.."/prof.txt", "w"); fh:write(n, " ", T.logic - l0, "\n")
  for a, c in pairs(cyc) do fh:write(string.format("%d %04X %d\n", a >> 16, a & 0xFFFF, c)) end
  fh:close(); T.log("%d frames, %d game frames", n, T.logic - l0)
end)
