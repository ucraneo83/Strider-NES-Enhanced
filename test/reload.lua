-- stage 9: what happens to camera, loaded rows, remainder and waiting steps when the speech is over and the stage is loaded again
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start("stage9"); local n = 0
  local function w(a, b) emu.addMemoryCallback(function(ad, v) if v ~= T.r(ad) and n < 70 and T.frame > 60 then n = n + 1
     T.log("frame %d: %04X %02X->%02X pc %04X A0=%02X C1=%02X cam %02X:%02X A5 %02X:%02X rest %02X", T.frame, ad, T.r(ad), v, emu.getState()["cpu.pc"], T.r(0xA0), T.r(0xC1), T.r(0x53F), T.r(0x53E), T.r(0xA6), T.r(0xA5), T.r(0x533)) end end, emu.callbackType.write, a, b, emu.cpuType.nes) end
  w(0xA5, 0xA6); w(0x53E, 0x53F); w(0x533, 0x533); w(0x56E, 0x57D); w(0x4B3, 0x4B6)
  for i = 1, 640 do T.w(0x569, 0x64); T.hold(i % 60 < 6 and "right+a" or "right"); T.wait(1) end; T.shot("end")
end)
