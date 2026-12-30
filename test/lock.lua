-- Buttons tied to game frames (not real ones), and a checksum of all game memory and sprites per game frame:
-- two ROMs that play the same give the same file (tools/lock.py). LEN = button presses
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.start(); local fh = io.open(T.out.."/lock.txt", "w"); local on, first = true, true
  local plan, rnd = {}, tonumber(os.getenv("SEED") or 777)
  for i = 1, tonumber(os.getenv("LEN") or 60) do rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF
    local b = ({"right+a","right","right+b","b","left","right+a","left+a","down+b"})[(rnd >> 16) % 8 + 1]
    for _ = 1, 5 + (rnd >> 20) % 12 do plan[#plan+1] = b end plan[#plan+1] = ""; plan[#plan+1] = "" end
  local n = 0
  -- the pad value goes in right after the game has read the pads: the emulator samples buttons at a fixed
  -- screen line, which would favour whichever ROM is done earlier
  local BIT = {a=0x80, b=0x40, up=8, down=4, left=2, right=1}
  T.onexec(0xC373, function() if not on then return end
    local v = 0; for b in (plan[n] or ""):gmatch("[^+]+") do v = v | BIT[b] end; T.w(0x47, v); T.w(0x48, 0) end)
  T.onexec(0xC15E, function() if not on then return end
    if first then first = false; T.w(0x4B, 16); T.w(0x4C, 16) end
    n = n + 1; if n > #plan then on = false end
    if n % 64 == 0 then T.w(0x569, 0x64) end
    local d = tonumber(os.getenv("DUMP") or -9)
    if n >= d - 2 and n <= d + 1 then local f = io.open(T.out.."/ram"..(n - d)..".bin", "wb"); for a = 0, 0x7FF do f:write(string.char(T.r(a))) end f:close() end
    local s, o = 0, 0
    for a = 0x200, 0x6FF do if a ~= 0x564 and a ~= 0x565 then s = (s * 31 + T.r(a)) & 0xFFFFFFFF end end
    for a = 0x700, 0x7FF do o = (o * 31 + T.r(a)) & 0xFFFFFFFF end
    fh:write(string.format("%02X %08X %08X %7.2f %7.2f\n", T.r(0x4B), s, o, T.wx() or 0, T.wy() or 0)) end)
  if not T.till(function() return not on end, #plan * 2) then error("run did not finish") end
  fh:close(); T.log("%d game frames in %d", n, T.frame)
end)
