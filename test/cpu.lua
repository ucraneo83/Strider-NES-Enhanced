-- CPU cycles the game needs per frame (main loop $C169 to $C15E, interrupts included), same walk on every ROM
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local t0, n, sum, max
  T.onexec(0xC169, function() t0 = emu.getState()["cpu.cycleCount"] end)
  T.onexec(0xC15E, function() if t0 and n then local c = emu.getState()["cpu.cycleCount"] - t0; n = n + 1; sum = sum + c; max = math.max(max, c) end end)
  local function part(name, x, y, face, keys, len)
    T.place(x, y, face); T.wait(12); n, sum, max = 0, 0, 0; T.hold(keys); T.wait(len)
    T.log("%-14s mean %5d  worst %5d  of 29780 cycles (%d frames)", name, sum // n, max, n); T.hold(""); n = nil end
  part("standing", 100, 911, 1, "", 60); part("walking", 40, 911, 1, "right", 60); part("on the slope", 780, 895, 1, "right", 30)
  part("pushing a wall", 112, 1679, 2, "left", 60); part("jumping", 60, 911, 1, "a", 40)
end)
