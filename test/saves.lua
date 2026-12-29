-- Enhanced Plus: the save slots in the real game. PHASE=1 begins with an empty battery memory, PHASE=2 is a new start
-- of the emulator with the battery file PHASE=1 left (same test name)
local T = dofile(os.getenv("ST").."/lib.lua")
local sav = emu.memType.nesSaveRam or emu.memType.nesWorkRam
local function S(a) return emu.read(a, sav) end
local function prog() local t = {} for i = 0, 4 do t[#t+1] = string.format("%02X", T.r(0x48B + i)) end return table.concat(t, " ") end
local function slots() local t = {} for a = 0, 47 do t[#t+1] = string.format("%02X", S(a)) .. (a % 16 == 15 and " |" or "") end return table.concat(t, " ") end
local function setprog(...) for i, v in ipairs{...} do T.w(0x48A + i, v) end end
local function title() return T.r(0xCB) == 6 end
local function toStage(limit) local f = T.frame
  while T.r(0xCB) ~= 0 or T.frame < f + 1500 do T.press("a", 4, 40) if T.frame > f + (limit or 4500) then return false end end
  T.wait(200) return true end
local wr = 0; emu.addMemoryCallback(function() wr = wr + 1 end, emu.callbackType.write, 0x6000, 0x602F, emu.cpuType.nes)
T.run(function()
  T.wait(200)
  if os.getenv("PHASE") == "1" then
    T.shot("p1-title"); T.log("slots at first start: %s", slots())
    T.press("right", 4, 30); T.shot("p1-right"); T.check(S(0x31) == 1, "right: slot 2"); T.press("left", 4, 30); T.press("left", 4, 30); T.check(S(0x31) == 2, "left twice: slot 3"); T.press("right", 4, 30)
    T.check(S(0x31) == 0, "right again: slot 1")
    T.press("start", 4, 200); T.check(toStage(), "new game reaches the first stage"); T.shot("p1-stage")
    T.log("progress %s  slots %s", prog(), slots()); T.check(S(0) == 0x53 or S(8) == 0x53, "slot 1 is in use after the game began")
    wr = 0; for i = 1, 12 do T.press("right", 12, 3); T.press("a", 6, 20) end; T.check(wr == 0, "playing without progress writes nothing (%d)", wr)
    setprog(0, 0x80, 0, 0x80, 0); T.wait(3); T.check(wr > 0, "a file found is saved within 3 pictures"); T.log("slots %s", slots())
    setprog(3, 0xC0, 0x80, 0xC0, 0x80); T.wait(3); T.log("level 4: %s", slots())
    T.wait(60); T.shot("p1-end")
  else
    T.shot("p2-title"); T.log("slots after the restart: %s", slots())
    T.press("start", 4, 200); for i = 1, 12 do T.wait(60); if i % 3 == 0 then T.shot("p2-go"..i) end end
    T.log("after GAME START: progress %s stage %d", prog(), T.r(0xCB)); T.check(prog() == "03 C0 80 C0 80", "progress is back")
    T.press("down", 4, 60); T.shot("p2-menu"); T.press("a", 4, 240); T.shot("p2-menu2"); T.log("stage %d progress %s", T.r(0xCB), prog())
    -- TRANSFER to a stage from the slot, then lose the game there: title again, the slot is still right
    emu.reset(); T.wait(200); T.press("start", 4, 420); T.press("a", 4, 120); T.shot("p2-transfer"); local f = T.frame
    while (T.r(0xCB) == 6 or T.r(0xCB) == 5) and T.frame < f + 2500 do T.press("a", 4, 60) end
    T.wait(300); T.shot("p2-stage"); T.log("stage %d health %d progress %s", T.r(0xCB), T.r(0x569), prog()); T.check(T.r(0xCB) ~= 6 and prog() == "03 C0 80 C0 80", "a stage begins with the slot's progress")
    T.w(0x569, 0); for i = 1, 16 do T.wait(60); if i % 4 == 0 then T.shot("p2-over"..i) end end
    f = T.frame; while T.r(0x4FC) ~= 0 and T.frame < f + 2500 do T.press("start", 4, 100) end
    T.log("after the game over: saving %d stage %d", T.r(0x4FC), T.r(0xCB)); T.wait(120); T.shot("p2-title-again")
    -- password: slot 2, the screen offers the current (empty) state, accept it digit by digit
    emu.reset(); T.wait(200); T.check(T.r(0x4FC) == 0, "the title saves nothing"); T.press("right", 4, 30); T.press("select", 4, 30); T.shot("p2-password-chosen")
    wr = 0; T.press("start", 4, 400); T.shot("p2-password"); T.check(wr == 0, "nothing written while the password is open")
    for i = 1, 14 do T.press("a", 4, 20) end; T.wait(200); T.shot("p2-accepted"); T.log("password game: %s slots %s", prog(), slots())
    T.check(S(16) == 0x53 or S(24) == 0x53, "slot 2 belongs to the password's game")
    -- erase slot 1
    emu.reset(); T.wait(200); T.press("left", 4, 30); T.hold("select"); T.wait(80); T.shot("p2-erasing"); T.wait(60); T.hold(""); T.wait(20); T.shot("p2-erased")
    T.check(S(0) ~= 0x53 and S(8) ~= 0x53, "slot 1 is erased"); T.check(S(16) == 0x53 or S(24) == 0x53, "slot 2 is still there")
    -- the title by itself: the demo begins, nothing is written
    wr = 0; local f = T.frame; T.till(function() return T.r(0xCB) == 0x0C end, 1500); T.log("demo after %d pictures", T.frame - f); T.wait(600); T.shot("p2-demo"); T.check(wr == 0, "the demo writes nothing")
  end
end)
