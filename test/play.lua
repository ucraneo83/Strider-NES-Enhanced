-- the same scripted buttons for 1400 frames: run, jump, attack, turn. Counts dropped frames and any use of
-- the two new RAM bytes (on the original ROM there must be none)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local uses, who = 0, {}
  local function hit() uses = uses + 1; local pc = emu.getState()["cpu.pc"]; who[string.format("%04X", pc)] = true end
  if os.getenv("BOOT") then
    emu.addMemoryCallback(hit, emu.callbackType.write, 0x564, 0x567, emu.cpuType.nes); emu.addMemoryCallback(hit, emu.callbackType.read, 0x564, 0x567, emu.cpuType.nes)
    T.wait(200); T.press("start", 4, 200); while T.r(0xCB) == 6 or T.frame < 450 do T.press("a", 4, 40) if T.frame > 4000 then error("stuck") end end
    T.wait(400)
  else
    T.start()
    -- CAM="right,left": other camera columns, to compare without a new build
    local a, b = (os.getenv("CAM") or ""):match("(%x+),(%x+)")
    if a then emu.write(0x4000 + 0x1A8D, tonumber(a, 16), emu.memType.nesPrgRom); emu.write(0x4000 + 0x1A98, tonumber(b, 16), emu.memType.nesPrgRom) end
    emu.addMemoryCallback(hit, emu.callbackType.write, 0x564, 0x567, emu.cpuType.nes); emu.addMemoryCallback(hit, emu.callbackType.read, 0x564, 0x567, emu.cpuType.nes)
    local l0, f0 = T.logic, T.frame
    T.hold("right"); T.wait(200); T.log("plain run: %d frames, %d dropped, x %.1f", T.frame - f0, T.frame - f0 - (T.logic - l0), T.wx())
    l0, f0 = T.logic, T.frame
    local rnd = tonumber(os.getenv("SEED") or 12345)
    for i = 1, 70 do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; local k = (rnd >> 16) % 8
      T.w(0x569, 0x64)
      T.press(({"right+a","right","right+b","a+right","left","right+a","b","down+right"})[k + 1], 5 + (rnd >> 20) % 12, 2)
      if i % 14 == 0 then T.shot(string.format("p%02d", i)); T.log("x %.0f y %.0f stage %d health %d", T.wx(), T.wy(), T.r(0xCB), T.r(0x569)) end end
    T.log("mixed play: %d frames, %d dropped", T.frame - f0, T.frame - f0 - (T.logic - l0))
  end
  local l = {}; for k in pairs(who) do l[#l+1] = k end; table.sort(l)
  T.log("uses of $0564-67: %d  %s", uses, table.concat(l, " "))
end)
