-- does the background of a picture belong to the same game step as its sprites? Robot play at normal speed
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local listCam, oamCam, w, n, moving, bad, big, dmas = nil, nil, 0, 0, 0, 0, 0, 0; local sx, sy
  local function cam() return T.r(0x53B) + 256 * (T.r(0x53C) & 1), T.r(0x53E) end
  local lists, ends, starts, why, tl = 0, 0, 0, {}, nil
  T.onexec(0xC15E, function() ends = ends + 1; if tl then local c = emu.getState()["cpu.cycleCount"] - tl; why.gap = math.max(why.gap or 0, c); why.sum = (why.sum or 0) + c; why.n = (why.n or 0) + 1; tl = nil end end)
  T.onexec(0xC834, function() listCam = {cam()}; lists = lists + 1; tl = emu.getState()["cpu.cycleCount"]; listAt = ends; listFD = T.r(0xFD) end)                                                        -- the sprite list is finished
  emu.addMemoryCallback(function() oamCam = listCam; dmas = dmas + 1; dmaNow = true end, emu.callbackType.write, 0x4014, 0x4014, emu.cpuType.nes)
  emu.addMemoryCallback(function() w = 0 end, emu.callbackType.read, 0x2002, 0x2002, emu.cpuType.nes)
  emu.addMemoryCallback(function(a, v) if w == 0 then sx = v; w = 1 else sy = v; w = 0 end end, emu.callbackType.write, 0x2005, 0x2005, emu.cpuType.nes)
  T.onexec(0xC10F, function() dmaNow = false end)
  T.onexec(0xC123, function() if not oamCam or not sx or T.r(0xA0) ~= 0x80 and T.r(0xA0) ~= 0x90 then return end n = n + 1
    local dx, dy = math.abs(sx - (oamCam[1] & 255)), math.abs(sy - oamCam[2]); dx = math.min(dx, 256 - dx); dy = math.min(dy, 240 - dy); if dx + dy > 0 then bad = bad + 1; local k = string.format("%s, FD %s, dma %s, d %d,%d", listAt == ends and "list done, step not ended" or "step ended", T.r(0xFD) == 0 and "0" or "busy", dmaNow and "yes" or "no", dx, dy); why[k] = (why[k] or 0) + 1; if dx + dy > 3 then big = big + 1 end end end)
  local dir, lx, stuck = "right", nil, 0; local f0 = T.frame
  while T.frame - f0 < tonumber(os.getenv("LEN") or 2500) do local act = rand(10); T.hold(act < 3 and dir.."+a" or act == 3 and dir.."+b" or act == 4 and "up+"..dir.."+a" or act == 5 and "down" or act == 6 and "b" or dir); T.w(0x569, 0x64); T.wait(6 + rand(14))
    local x = T.wx(); if lx and math.abs(x - lx) < 2 then stuck = stuck + 1 else stuck = 0 end; lx = x; if stuck > 5 + rand(6) then dir = dir == "right" and "left" or "right"; stuck = 0 end end
  T.log("%d pictures: background and sprites of different steps in %d, by more than 3 pixels in %d", n, bad, big)
  local l = {}; for k, v in pairs(why) do if k ~= "gap" and k ~= "sum" and k ~= "n" then l[#l+1] = {k, v} end end; table.sort(l, function(a, b) return a[2] > b[2] end)
  T.log("from the finished list to the end of the step: %d cycles on average, %d at most", (why.sum or 0) // math.max(1, why.n or 0), why.gap or 0); for i = 1, math.min(12, #l) do T.log("  %4d x %s", l[i][2], l[i][1]) end
end)
