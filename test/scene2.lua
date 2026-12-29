local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local n = 0; local function w(a, b) emu.addMemoryCallback(function(ad, v) if T.frame > 2100 and v ~= T.r(ad) and n < 40 then n = n + 1
     T.log("frame %d: %04X %02X->%02X pc %04X", T.frame, ad, T.r(ad), v, emu.getState()["cpu.pc"]) end end, emu.callbackType.write, a, b, emu.cpuType.nes) end
  w(0xA5, 0xA6); w(0x53D, 0x53F); w(0xAC, 0xAC)
  T.wait(200); T.press("start", 4, 200)
  while T.frame < 2322 do if T.frame % 44 < 4 then T.hold("a") else T.hold("") end; T.wait(1) end
  local s = emu.getState(); T.log("cam %02X:%02X A5 %02X:%02X scroll reg v %s t %s", T.r(0x53F), T.r(0x53E), T.r(0xA6), T.r(0xA5), tostring(s["ppu.videoRamAddr"]), tostring(s["ppu.tmpVideoRamAddr"]))
  for r = 0, 29 do local z = {}; for c = 8, 23 do z[#z+1] = string.format("%02X", emu.read(0x2000 + r * 32 + c, emu.memType.nesPpuMemory)) end; T.log("%2d %s", r, table.concat(z, " ")) end end)
