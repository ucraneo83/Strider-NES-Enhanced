-- the state of the picture during a speech in a stage
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE")); T.w(0x48F, 0x80); local c = {}; for _, a in ipairs{0xC15E, 0xC023, 0xC046, 0xC049, 0xC01A, 0xC834, 0xC2E8} do c[a] = 0; T.onexec(a, function() c[a] = c[a] + 1 end) end
  local tab = {}; local dma = 0; emu.addMemoryCallback(function() dma = dma + 1 end, emu.callbackType.write, 0x4014, 0x4014, emu.cpuType.nes)
  for n = 1, 420 do T.hold(n < 260 and T.wx() > 388 and "left" or ""); T.wait(1); if n % 20 == 0 then local s = {}; for a, v in pairs(c) do s[#s+1] = string.format("%04X:%d", a, v); c[a] = 0 end; table.sort(s)
    T.log("%d FF %02X FD %02X 4A0 %02X 46 %02X 51 %02X E3 %02X | cam %02X %02X %02X %02X shown %02X %02X %02X %02X | scroll reg %s | dma %d | %s", n, T.r(0xFF), T.r(0xFD), T.r(0x4A0), T.r(0x46), T.r(0x51), T.r(0x4E3), T.r(0x53B), T.r(0x53C), T.r(0x53E), T.r(0x53F), T.r(0x5BB), T.r(0x5BC), T.r(0x5BD), T.r(0x5BE), "", dma, table.concat(s, " ")); dma = 0 end end end)
