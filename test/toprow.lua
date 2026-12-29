-- who writes the row of the screen memory that is the top row on the screen?
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local adr, seen, n = 0, {}, 0
  local function st() local z = {}; for _, a in ipairs{0xA0,0xA1,0xA2,0xA3,0xA4,0xA5,0xA6,0xAC,0xAD,0xAE,0xCA,0xE0,0xE1,0xE2,0x517,0x530,0x531,0x532,0x533,0x534,0x535,0x53B,0x53C,0x53E,0x53F,0x45} do z[#z+1] = string.format("%X=%02X", a, T.r(a)) end return table.concat(z, " ") end
  T.log("start %s", st())
  local hi
  emu.addMemoryCallback(function(a, v) if hi then adr = hi * 256 + v; hi = nil else hi = v & 0x3F end end, emu.callbackType.write, 0x2006, 0x2006, emu.cpuType.nes)
  emu.addMemoryCallback(function() hi = nil end, emu.callbackType.read, 0x2002, 0x2002, emu.cpuType.nes)
  local inc = 1; emu.addMemoryCallback(function(a, v) inc = v & 4 ~= 0 and 32 or 1 end, emu.callbackType.write, 0x2000, 0x2000, emu.cpuType.nes)
  emu.addMemoryCallback(function(a, v) local top = T.r(0x53E) >> 3
    if adr >= 0x2000 and adr < 0x3000 and (adr & 0x3FF) < 0x3C0 and (adr & 0x3FF) >> 5 == top and n < 14 then n = n + 1
      T.log("frame %d: tile %02X to %04X from pc %04X  %s", T.frame, v, adr, emu.getState()["cpu.pc"], st())
      local b = {}; for i = 0x134, 0x15B do b[#b+1] = string.format("%02X", T.r(i)) end; T.log("    0134: %s", table.concat(b, " ")) end
    adr = adr + inc end, emu.callbackType.write, 0x2007, 0x2007, emu.cpuType.nes)
  T.hold("right"); T.wait(120); T.log("end %s", st())
end)
