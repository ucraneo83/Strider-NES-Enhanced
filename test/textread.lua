local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local seen, n = {}, 0
  emu.addMemoryCallback(function(a, v) local s = emu.getState(); n = n + 1
    local k = string.format("%04X ptr %02X%02X left %02X stage %d", s["cpu.pc"], T.r(0x50), T.r(0x4F), T.r(0x51), T.r(0xCB)):gsub("left %x%x", "")
    if not seen[k] then seen[k] = true; local z = {}; for i = 0x582, 0x5BF do z[#z+1] = string.format("%02X", T.r(i)) end
      T.log("frame %d: reads %04X=%02X at %s, left %02X, ppu %04X, line %d", T.frame, a, v, k, T.r(0x51), s["ppu.videoRamAddr"] or 0, s["ppu.scanline"]); if #seen < 1 and n < 400 then T.log("   0582: %s", table.concat(z, " ")) end; if n < 200 then T.shot("f"..T.frame) end end end,
    emu.callbackType.read, 0x58F, 0x5BF, emu.cpuType.nes)
  T.wait(200); T.press("start", 4, 200); while T.r(0xCB) ~= 0 or T.frame < 2300 do T.press("a", 4, 40) if T.frame > 4000 then error("stuck") end end
  T.wait(100); T.log("reads %d", n)
end)
