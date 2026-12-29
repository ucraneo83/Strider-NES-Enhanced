-- every sprite list sent to the screen is the last finished one, whole, with the camera of its step
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() T.start(os.getenv("STATE") or "start"); local last, cam, live, spare, bad, badcam, skip = nil, nil, 0, 0, 0, 0, 0; local cb = T.r(0xCB)
  local function snap(p) local t = {}; for i = 0, 255 do t[i+1] = string.char(emu.read(p + i, emu.memType.nesDebug)) end; return table.concat(t) end
  local function c4(a) return T.r(a)..","..T.r(a+1)..","..T.r(a+2)..","..T.r(a+3) end
  T.onexec(0xC161, function() if T.r(0x4B) ~= T.r(0x4C) or not last then last = snap(0x700); cam = c4(0x53B) end end) -- back in the main loop
  T.onexec(0xC523, function() end)
  emu.addMemoryCallback(function(a, v) local s = snap(v * 256); if v == 7 then live = live + 1 else spare = spare + 1; if last and s ~= last then bad = bad + 1 end; if c4(0x5BB) ~= cam then badcam = badcam + 1 end end end, emu.callbackType.write, 0x4014, 0x4014, emu.cpuType.nes)
  for i = 1, 900 do if T.r(0xCB) ~= cb then break end; local h = (i // 300) % 2 == 0 and "right" or "left"; if i % 90 < 14 then h = h.."+a" end; if i % 8 < 4 then h = h.."+b" end; T.hold(h); T.w(0x569, 0x14); T.wait(1) end
  T.log("sent: the finished list itself %d times, the copy %d times", live, spare); T.check(spare > 20, "the copy was used"); T.check(bad == 0, "copies that are not the last finished list: %d", bad); T.check(badcam == 0, "copies with another camera: %d", badcam) end)
