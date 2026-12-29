-- every tile look-up of a robot run: row, column, line, pixel in steps of 8; one line per game step (docs: used to choose the slot rule)
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function() local L = {}; for l in io.lines(os.getenv("ST").."/../build/u/s.lbl") do local a, n = l:match("al (%x+) %.(%S+)"); if a then L[n] = tonumber(a, 16) end end
  T.start(os.getenv("STATE")); local fh, cur = io.open(T.out.."/look.txt", "w"), {}
  T.onexec(L.lookKey, function() local a = emu.getState()["cpu.a"]; cur[#cur+1] = string.format("%x.%x.%x.%x", a, T.r(0x0A), T.r(7) >> 3, T.r(9) >> 3) end)
  T.onexec(L.forgetTiles, function() cur[#cur+1] = "F" end)
  T.onexec(0xC15E, function() fh:write(table.concat(cur, " "), "\n"); cur = {} end)
  local rnd = tonumber(os.getenv("SEED") or 1) * 7919 + 13; local function rand(n) rnd = (rnd * 1103515245 + 12345) & 0x7FFFFFFF; return (rnd >> 16) % n end
  local dir, lx, stuck = "right", nil, 0; local f0 = T.frame
  while T.frame - f0 < 1800 do local act = rand(10); T.hold(act < 3 and dir.."+a" or act == 3 and dir.."+b" or act == 4 and "up+"..dir.."+a" or act == 5 and "down" or act == 6 and "b" or dir); T.w(0x569, 0x64); T.wait(6 + rand(14))
    local x = T.wx(); if lx and math.abs(x - lx) < 2 then stuck = stuck + 1 else stuck = 0 end; lx = x; if stuck > 5 + rand(6) then dir = dir == "right" and "left" or "right"; stuck = 0 end end
  fh:close(); T.log("recorded") end)
