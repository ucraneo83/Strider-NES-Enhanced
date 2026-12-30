-- from the title into the first stage: every change of the loaded row ($A5/$A6), the camera ($053E/F), its remainder ($0533) and the steps
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local n, last = 0, {}
  local function w(a, b) emu.addMemoryCallback(function(ad, v) if T.frame > 2080 and last[ad] ~= v and n < 45 and not (ad == 0x517 and (v == 0 or v % 4 == 1)) then n = n + 1; last[ad] = v
      T.log("frame %d: %04X=%02X at pc %04X stage %X A0=%02X C1=%02X cam %02X:%02X A5 %02X:%02X rest %02X", T.frame, ad, v, emu.getState()["cpu.pc"], T.r(0xCB), T.r(0xA0), T.r(0xC1), T.r(0x53F), T.r(0x53E), T.r(0xA6), T.r(0xA5), T.r(0x533)) end end, emu.callbackType.write, a, b, emu.cpuType.nes) end
  w(0xA5, 0xA5); w(0x53E, 0x53F); w(0x533, 0x533); w(0x56E, 0x57D); w(0x517, 0x517)
  T.wait(200); T.press("start", 4, 200); while T.r(0xCB) ~= 0 or T.frame < 2300 do T.press("a", 4, 40) if T.frame > 4000 then error("stuck") end end
  T.wait(200); T.log("end cam %02X:%02X A5 %02X:%02X", T.r(0x53F), T.r(0x53E), T.r(0xA6), T.r(0xA5))
end)
