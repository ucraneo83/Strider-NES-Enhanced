-- Strider (NES) test base for the headless Mesen harness.
--   local T = dofile(os.getenv("ST").."/lib.lua"); T.run(function() ... end)
-- The function runs as a coroutine, one step per frame.
local T = {}
local out = os.getenv("OUT") or "."
local ram, prg = emu.memType.nesInternalRam, emu.memType.nesPrgRom
local logf = io.open(out .. "/log.txt", "w")
T.out, T.frame, T.held, T.fails = out, 0, {}, 0
function T.log(...) logf:write(string.format(...) .. "\n"); logf:flush() end
function T.check(ok, ...)
  T.log((ok and "ok    " or "FAIL  ") .. string.format(...))
  if not ok then T.fails = T.fails + 1 end
  return ok
end
function T.r(a) return emu.read(a, ram) end
function T.w(a, v) emu.write(a, v & 255, ram) end
function T.rom(bank, a) return emu.read(bank * 0x4000 + (a & 0x3FFF), prg) end
-- 16.8 values
function T.s16(lo, hi) local v = T.r(lo) + 256 * T.r(hi); if v >= 32768 then v = v - 65536 end return v / 256 end
-- player: world position (screen + camera; the camera's Y pages are 240 lines)
-- positions are taken when the game has finished a logic frame (main loop $C15E), never half-way through one
local function wx() return T.r(0x508) + T.r(0x53B) + 256 * T.r(0x53C) + (T.r(0x507) + T.r(0x53A)) / 256 end
local function wy() return T.r(0x50B) + T.r(0x53E) + 240 * T.r(0x53F) + (T.r(0x50A) + T.r(0x53D)) / 256 end
local px, py; T.logic = 0
emu.addMemoryCallback(function() px, py = wx(), wy(); T.logic = T.logic + 1 end, emu.callbackType.exec, 0xC15E, 0xC15E, emu.cpuType.nes)
function T.wx() return px or wx() end
function T.wy() return py or wy() end
function T.wait(n) for _ = 1, n or 1 do coroutine.yield() end end
function T.hold(b) T.held = {}; for x in (b or ""):gmatch("[^+]+") do T.held[x] = true end end
function T.press(b, n, after) T.hold(b); T.wait(n or 3); T.hold(""); T.wait(after or 3) end
function T.till(cond, n) for _ = 1, n or 600 do if cond() then return true end coroutine.yield() end return false end
function T.shot(name)
  local fh = io.open(string.format("%s/%s.png", out, name), "wb"); fh:write(emu.takeScreenshot()); fh:close()
end
function T.onexec(a, fn) return emu.addMemoryCallback(fn, emu.callbackType.exec, a, a, emu.cpuType.nes) end
local function once(fn)          -- savestates only work inside an exec callback
  local ref, done
  ref = emu.addMemoryCallback(function() if not done then done = true; fn() end end,
    emu.callbackType.exec, 0xC161, 0xC161, emu.cpuType.nes)
  T.till(function() return done end, 60)
  emu.removeMemoryCallback(ref, emu.callbackType.exec, 0xC161, 0xC161, emu.cpuType.nes)
  if not done then T.log("FAIL  savestate point not reached"); T.fails = T.fails + 1 end
end
function T.mark() local s; once(function() s = emu.createSavestate() end); return s end
-- buttons are let go first: anything still held would reach the first frame of the restored state
function T.back(s) T.held = {}; once(function() emu.loadSavestate(s) end) end
function T.savefile(f) local s = T.mark(); local fh = io.open(f, "wb"); fh:write(s); fh:close() end
function T.loadfile(f) local fh = assert(io.open(f, "rb")); local s = fh:read("a"); fh:close(); T.back(s) end
emu.addEventCallback(function() emu.setInput(T.held, 0) end, emu.eventType.inputPolled)
function T.finish()
  T.log("%s: %d failed, frame %d", T.fails == 0 and "PASS" or "FAIL", T.fails, T.frame)
  emu.stop(T.fails == 0 and 0 or 1)
end
function T.run(fn)
  local co = coroutine.create(fn)
  emu.addEventCallback(function()
    T.frame = T.frame + 1
    if coroutine.status(co) == "dead" then return end
    local ok, err = coroutine.resume(co)
    if not ok then T.fails = T.fails + 1; T.log("ERROR %s", tostring(err)); T.finish()
    elseif coroutine.status(co) == "dead" then T.finish() end
  end, emu.eventType.endFrame)
end
-- put the player at a world position (collision reads the map in ROM, so no redraw is needed)
function T.place(wx, wy, face, cx, sy)
  local camx = cx or math.max(0, wx - 128); local camy = math.max(0, wy - (sy or 160))
  T.w(0x508, wx - camx); T.w(0x507, 0); T.w(0x50B, wy - camy); T.w(0x50A, 0)
  T.w(0x53A, 0); T.w(0x53B, camx & 255); T.w(0x53C, camx >> 8)
  T.w(0x53D, 0); T.w(0x53E, camy % 240); T.w(0x53F, camy // 240)
  for _, a in ipairs{0x512,0x513,0x514,0x515,0x527,0x540,0x541,0x545,0x54D,0x54E,0x54F,0x563} do T.w(a, 0) end
  T.w(0x51B, face or 1); T.w(0x56D, 0); T.w(0x569, 0x64); T.w(0x561, T.r(0x561) & 0xFE)
  T.w(0x500, T.r(0x500) & 0xFD); T.w(0x56C, 0); T.w(0x519, 0); T.w(0x560, 0)   -- not on a lift
end
function T.start(st) T.wait(5); T.loadfile(os.getenv("STATES").."/"..(st or "start")..".mss"); T.wait(3) end
function T.state()
  return string.format("wx %7.2f wy %7.2f vx %5.2f vy %5.2f face %d jt %02X tbl %d climb %d feet %X/%X head %X side %X",
    T.wx(), T.wy(), T.s16(0x512,0x513), T.s16(0x514,0x515), T.r(0x51B), T.r(0x527), T.r(0x528), T.r(0x545),
    T.r(0x55E), T.r(0x54C), T.r(0x553), T.r(0x55A))
end
return T
