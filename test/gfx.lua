-- where in the picture does the interrupt handler finish? The PPU shows lines 0-239; blanking is 241-260.
-- Also counts sprites per line (the NES shows 8) and takes pictures of the worst frames.
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(os.getenv("STATE")); local PX = tonumber(os.getenv("PX") or 0)
  if PX > 0 then T.place(PX, tonumber(os.getenv("PY") or 911), 1, nil, 191); T.wait(12) end
  local on, dma, late, worst, hist = nil, nil, 0, -1, {}
  local function line() local s = emu.getState(); return s["ppu.scanline"], s["ppu.cycle"] end
  T.onexec(0xC116, function() dma = line() end)                 -- sprite copy
  T.onexec(0xC120, function() local l = line(); on = l          -- picture on again
    if l < 241 and l >= 0 then late = late + 1; hist[l] = (hist[l] or 0) + 1; if l > worst then worst = l end end end)
  local plan, rnd = {}, tonumber(os.getenv("SEED") or 777)
  local frames, over, overlines, maxs, shots = 0, 0, 0, 0, 0; local camy = {}
  for i = 1, tonumber(os.getenv("LEN") or 45) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF
    local b = ({"right+a","right","right","right+b","right","right+a","left+a","right"})[(rnd >> 16) % 8 + 1]
    T.hold(b); T.w(0x569, 0x64)
    for _ = 1, 6 + (rnd >> 20) % 12 do on = nil; T.wait(1); frames = frames + 1
      local cnt = {}; for k = 0, 63 do local y = T.r(0x700 + 4*k); if y < 239 then for l = y + 1, math.min(y + 8, 239) do cnt[l] = (cnt[l] or 0) + 1 end end end
      local m = 0; for l, c in pairs(cnt) do if c > 8 then overlines = overlines + 1 end if c > m then m = c end end
      if m > 8 then over = over + 1 end; if m > maxs then maxs = m end
      local cy = T.r(0x53E) % 8; camy[cy] = (camy[cy] or 0) + 1
      if on and on >= 0 and on < 241 and shots < 4 then shots = shots + 1; T.shot(string.format("late%d_line%d", shots, on)) end end end
  local h = {}; for l = 0, 240 do if hist[l] then h[#h+1] = l..":"..hist[l] end end
  T.log("%d frames; picture switched on too late in %d (worst: line %d) [line:count %s]", frames, late, worst, table.concat(h, " "))
  T.log("frames with more than 8 sprites on a line: %d, lines %d, most on one line %d", over, overlines, maxs)
  local c = {}; for k = 0, 7 do if camy[k] then c[#c+1] = k..":"..camy[k] end end
  T.log("camera height modulo 8: %s; camera y %d", table.concat(c, " "), T.r(0x53E)); T.shot("end")
end)
