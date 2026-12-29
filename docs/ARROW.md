# The arrow to the next goal (Enhanced Plus, trial in Kazakh)

White arrow, 16 x 16, beside H and E, always visible. It points along the real way, not straight at the goal: along beams, down through pipes, round walls. The goals and
their order are those of the pause menu (`goalList` in `src/goal5.s`). There is no arrow
- in the other countries (trial),
- where no way is known (a few places in room 1,7),
**Back to the ship:** when a file waits for the Blue Dragon, or the next goal is in another country, the arrow leads to the place where Strider landed (room 0,3, the left
32 pixels). A jump there goes up to the ship (`$9BD6`, places in `$9F7D`); the game never says so. The arrow points up there.

There is no arrow either
- while a room changes, in speeches and menus, and in a picture with 61 or more sprites.

## How it works
`tools/routes/field.cpp` explores the stage from the start, as `solve.cpp` (docs/ROUTES.md), then works back from the goal: for every place on the ground the
direction of the next 80 pixels, up or down beside a passage that is on the way. A room has 4 x 4 parts of 64 x 60 pixels; a part gets the direction most of its ground
has. Kazakh: 5 goals and the ship, 384 bytes of room tables and 920 of patterns.

Rules found by following the arrow (build 7):
- the easiest way, not the shortest: a jump off a wall counts like 250 steps;
- up or down only where the way really begins like that; if one first has to walk, the arrow is a diagonal to that side;
- when climbing, to the place to jump from, and from there to the next ledge, not to the one after it;
- below a gap, where a fall is long, how to steer while falling; not where a jump over the gap passes;
- a passage (`$9F51`) is an entrance, not a pair of ends: the first of two is entered with Down, the second by jumping into it, `00 00` is none; Strider flies on until
  the pipe ends. Rooms with bit 7 or 3 set: by itself, bit 3: sideways, both: another stage;
- files and keys drop to the ground, so the goal is there.

| Where | |
|---|---|
| bank 13 `$9F90`, `$A340`, `$A3C0`, `$A540` | patterns, way to the ship, tables, code (`src/arrow13.s`). No graphics list, tile set or animation loads these stretches; never read in nine stages |
| battery memory `$6800-` | the code runs here: it is needed in every step and reads three banks. The title copies it |
| `$603C-603F` | loaded shape, direction shown, direction, last direction found |
| sprites `$07F0-07FF` | the last four places of the list |
| tiles `$58-5B` | one of three shapes at a time (up, right, up and right; the rest by mirroring) |

The tiles: every picture of the game was drawn by its own code (`test` of 2026-12-27): `$58-5B` belong to four single sparks (pictures `$94-97`) of an object that goes with a
stronger enemy. In Kazakh they were never seen. If a spark there ever looks like a piece of the arrow, this is why.

A new shape goes through the game's own 64 bytes at `$05C0`, which moving background pictures use too. It is put there only when nobody waits for that buffer and the step is in
time. When a file appears the game loads eight tiles of its own, the last four of them over the arrow, and never shows those. The arrow sees that at `$EA/$EB` (its own loads
have `$40` more in the address, which the picture chip ignores) and loads itself again. Build 6 did neither: blue bits instead of the arrow.

A step costs 326 cycles more (1.1 % of a picture), every 8th step about 1,120. The arrow turns when the same direction is found twice, 8 steps apart.

## Tested
`test/arrow_sim.py`: every goal, room and part against the tables, all drawings, loading, and all the times it must not be there. In the emulator `test/arrow.lua`,
`test/arrowrobot.lua`, `test/pit.lua` and the playthrough:

**`test/follow.lua`, a player who follows the arrow.** The direction comes only from the arrow; the ground near Strider says when to jump. Health is kept up.
Build 7 (`0CC4B7BB`), in one chain with the real menus:

| Way | Time of the robot |
|---|---|
| start -> file 1 | 36 s |
| file 1 -> the ship | 54 s |
| ship: ANALYZE, TRANSFER to Kazakh | |
| start -> file 2, with the man speech and the file | 160 s |

Wrong arrow tiles: in no picture. The robot is a poor climber: most of the time to file 2 goes into missed jumps in the shaft of rooms 7,5 to 7,3, not into a wrong way.

**Not tested:** file 3, key 4 and the boss, which need things from other countries; real hardware.
