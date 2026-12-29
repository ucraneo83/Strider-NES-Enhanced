-- the spike floor of the user's picture (room 1,5): falls in as the player does, walks left over the spikes, jumps into the pipe
local T = dofile(os.getenv("ST").."/lib.lua"); local wr = emu.memType.nesSaveRam; local function dir() return emu.read(0x3D, wr) end
T.run(function() T.start("start"); local seen, last, none, n = {}, nil, 0, 0
  local function look() n = n + 1; local x, y = T.wx() // 1, T.wy() // 1; local d = dir(); if d == 255 then none = none + 1 end
    local rx, ry = x // 256 | 0, y // 240 | 0; local k = string.format("%d,%d:%d", rx, ry, d); if k ~= last then seen[#seen+1] = k; last = k; if ry == 5 and #seen < 60 then T.shot(string.format("%02d_%d%d_%d", #seen, rx, ry, d)) end end; return rx, ry, x, y end
  local rx, ry, x, y; local i, up = 0, false
  while i < 2600 do i = i + 1; rx, ry, x, y = look(); T.w(0x569, 0x64); local h
    if ry <= 3 and not up then h = x < 992 and "right" or x > 1012 and "left" or "down"; if h ~= "down" and i % 90 < 14 then h = h.."+a" end
    elseif ry == 4 and not up then h = "left"; if x > 700 and i % 45 < 16 then h = "left+a" end
    elseif ry >= 5 then up = true; h = "left"; if x % 256 < 60 and rx == 0 then h = x > 44 and "left" or x < 36 and "right" or ""; if i % 50 < 25 then h = (h == "" and "a" or h.."+a") end elseif i % 45 < 22 then h = h.."+a" end
    else break end
    T.hold(h); T.wait(1) end
  T.log("%d pictures, no arrow in %d; end at %d,%d room %d,%d", n, none, x, y, rx, ry); T.log("%s", table.concat(seen, " ")); T.check(up and ry == 4, "up through the pipe into the room above") end)
