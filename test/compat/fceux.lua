-- runs the common plan in FCEUX. PLAN, OUT from the environment
local out = os.getenv("OUT"); local log = io.open(out .. "/log_" .. os.getenv("TAG") .. ".txt", "w"); local fails, frames, pads = 0, 0, {}
local function say(s) log:write(s .. "\n"); log:flush() end
local N = {a = "A", b = "B", left = "left", right = "right", up = "up", down = "down", start = "start", select = "select"}
local function set(s) pads = {}; for x in s:gmatch("[^+]+") do if N[x] then pads[N[x]] = true end end end
local function run(n) for _ = 1, n do joypad.set(1, pads); emu.frameadvance(); frames = frames + 1 end end
local ram = memory.readbyte
emu.speedmode("maximum")
do
  for l in io.lines(os.getenv("PLAN")) do local w = {}; for x in l:gmatch("%S+") do w[#w+1] = x end; local a, b = tonumber(w[2] or "", 16), tonumber(w[3] or "", 16); local c = w[1]
    if c == "wait" then run(tonumber(w[2])) elseif c == "press" then set(w[2]); run(tonumber(w[3])); set(""); run(tonumber(w[4])) elseif c == "poke" then memory.writebyte(a, b)
    elseif c == "tapuntil" then a, b = tonumber(w[3], 16), tonumber(w[4], 16); local m = tonumber(w[5]); while m > 0 and ram(a) ~= b do set(w[2]); run(4); set(""); run(40); m = m - 44 end; if ram(a) ~= b then fails = fails + 1; say("FAIL  " .. l) end
    elseif c == "peek" or c == "save" then local t = {}; local o = c == "save" and 0x6000 or 0; for i = 0, tonumber(w[3]) - 1 do t[#t+1] = string.format("%02X", ram(o + a + i)) end; say(c .. " " .. w[2] .. ": " .. table.concat(t, " "))
    elseif c == "check" or c == "checksave" then local v = ram((c == "check" and 0 or 0x6000) + a); if v ~= b then fails = fails + 1 end; say((v == b and "ok     " or string.format("FAIL  (%02X) ", v)) .. table.concat(w, " ", 4))
    elseif c == "shot" then gui.savescreenshotas(out .. "/" .. w[2] .. ".png"); run(2) end end end
say(string.format("%s: %d failed, %d frames", fails == 0 and "PASS" or "FAIL", fails, frames)); log:close()
emu.exit()
