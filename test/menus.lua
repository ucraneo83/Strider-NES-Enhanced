-- the pause menu in the game: opening time, goal box, cursor memory, a trick, closing with B and with Select.
-- In step with the game: `menu` counts frames of the menu's own loop, `play` those of normal play
local T = dofile(os.getenv("ST").."/lib.lua")
T.run(function()
  local new = os.getenv("NEW") ~= "0"
  T.start(); T.w(0x567, 0); local menu, play = 0, 0
  T.onexec(0xA7A2, function() if T.r(0x5E) == 0xF9 then menu = menu + 1 end end)      -- $A7A2: reads the buttons
  T.onexec(0x83C3, function() if T.r(0x5E) == 0xF9 then play = play + 1 end end)      -- $83C3: moves the player
  local function open() menu = 0; T.press("select", 3, 0); local n = 3; while menu < 2 and n < 300 do T.wait(1); n = n + 1 end; T.wait(8); return n end
  local function closed(b) play = 0; T.press(b, 3, 0); play = 0; local ok = T.till(function() return play > 5 end, 300); T.wait(20); return ok end
  local n = open(); T.shot("1_new_game"); T.log("menu takes buttons %d frames after Select", n); T.check(T.r(0x4B7) == 0, "cursor at the top in a new game")
  T.check(closed("select"), "Select closes it"); T.shot("2_back")
  T.w(0x48B, 9); T.w(0x48C, 0xC0); T.w(0x48D, 0xE1); T.w(0x48E, 0xC0); T.w(0x48F, 0xC0); T.w(0x56B, 100); T.w(0x569, 40)
  open(); T.shot("3_level10"); for i = 1, 5 do T.press("down", 3, 6) end; T.check(T.r(0x4B7) == 5, "cursor moves down to %d", T.r(0x4B7))
  if new then T.check(closed("b"), "B closes it") else T.check(closed("select"), "Select closes it") end
  open(); T.check(T.r(0x4B7) == 0, "closing without choosing is not remembered (cursor %d)", T.r(0x4B7)); T.press("down", 3, 6); T.press("down", 3, 6); T.check(T.r(0x4B7) == 2, "on MEDICAL (0 is no trick, 1 is FIRE)")
  local e, h = T.r(0x56B), T.r(0x569); T.check(closed("a"), "A uses the trick and closes the menu")
  T.check(T.r(0x56B) == e - 10 and T.r(0x569) == h + 20, "energy %d -> %d, health %d -> %d", e, T.r(0x56B), h, T.r(0x569)); T.shot("4_after_trick")
  open(); T.log("cursor next time: %d", T.r(0x4B7)); if new then T.check(T.r(0x4B7) == 2, "MEDICAL is remembered") end; T.shot("5_remembered"); T.check(closed("select"), "closed")
  T.w(0x48B, 0); T.w(0x48E, 0x80); T.w(0x48F, 0); open(); T.check(T.r(0x4B7) == 0, "at level 1 a trick he does not know is not chosen"); T.shot("6_analyse"); T.check(closed("select"), "closed")
  local x = T.wx(); T.hold("left"); T.wait(20); T.check(T.wx() < x, "he walks on afterwards"); T.shot("7_walk")
end)
