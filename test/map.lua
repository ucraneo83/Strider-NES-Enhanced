-- writes the stage's collision map (8x8 cells, one hex digit each) to map.txt
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  T.wait(5); T.loadfile(os.getenv("STATES").."/"..(os.getenv("STATE") or "start")..".mss"); T.wait(3)
  local bank = T.rom(15, 0xCE19 + T.r(0xCB)); local function p(z) return T.r(z) + 256 * T.r(z+1) end
  T.log("stage %d bank byte %02X scr %04X blk %04X map %04X", T.r(0xCB), bank, p(0xCE), p(0xCC), p(0xA7))
  local b = (bank + 8) & 15
  local function rd(a) if a >= 0xC000 then return T.rom(15, a) elseif a >= 0x8000 then return T.rom(b, a) else return T.r(a) end end
  local fh = io.open(T.out.."/map.txt", "w")
  for cy = 0, 8*30-1 do
    local row = {}
    for cx = 0, 8*32-1 do
      local y, x = (cy % 30) * 8, (cx % 32) * 8
      local scr = rd(p(0xA7) + (cy // 30) * 8 + cx // 32)
      local blk = rd((p(0xCE) + scr * 64 + ((y >> 2) & 0x38) + (x >> 5)) & 0xFFFF)
      local tile = rd((p(0xCC) + blk * 5 + ((y >> 3) & 2) + ((x >> 4) & 1)) & 0xFFFF)
      local v = T.rom(15, 0xDE85 + ((T.r(0x600 + tile) * 2) & 255) + ((y >> 3) & 1))
      row[#row+1] = string.format("%X", (x & 8 ~= 0) and (v & 15) or (v >> 4))
    end
    fh:write(table.concat(row), "\n")
  end
  fh:close()
  -- check against the game's own answers while walking right
  local bad, n = 0, 0
  emu.addMemoryCallback(function() n = n + 1 end, emu.callbackType.exec, 0xDFB8, 0xDFB8, emu.cpuType.nes)
  T.hold("right"); T.wait(30); T.log("probes per frame %.1f", n / 30)
end)
