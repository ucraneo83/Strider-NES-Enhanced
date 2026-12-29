-- original ROM: does anything but the controller routine itself look at the second pad ($48, $4A, $55, $5B)?
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); local w, n = {}, 0
  for _, a in ipairs{0x48, 0x4A, 0x55, 0x5B} do emu.addMemoryCallback(function(ad) local pc = emu.getState()["cpu.pc"]; if pc < 0xC368 or pc > 0xC3C6 then n = n + 1; w[string.format("%02X at %04X", ad, pc)] = true end end, emu.callbackType.read, a, a, emu.cpuType.nes) end
  for i = 1, 1200 do T.w(0x569, 0x64); T.hold(i % 400 < 6 and "select" or i % 60 < 8 and "right+a" or i % 60 < 14 and "right+b" or i % 200 < 60 and "left" or "right"); T.wait(1) end
  local l = {}; for k in pairs(w) do l[#l+1] = k end; T.check(n == 0, "reads of the second pad outside its routine: %d %s", n, table.concat(l, ", ")) end)
