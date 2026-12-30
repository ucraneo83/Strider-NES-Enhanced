# The arrow to the next goal (Enhanced Plus)

White arrow, 16 x 16, beside H and E, always visible. It points along the real way, not straight at the goal: along beams, down through pipes, round walls. The goals and
their order are those of the pause menu (`goalList` in `src/goal5.s`). Builds 6 to 8 had it in Kazakh only; since build 9 it works in every country.

**Back to the ship:** when a file waits for the Blue Dragon, or the next goal is in another country, the arrow leads to the place where Strider landed (the left 32 pixels of that
room). A jump there goes up to the ship (`$9BD6`, places in `$9F7D`); the game never says so. The arrow points up there. File 3 and key 5 bring him back by themselves.

There is no arrow in the ship and in the Red Dragon, while a room changes, in speeches and menus, and in a picture with 61 or more sprites.

**Off switch:** on the map page (pause menu, then Start) Up or Down turns the arrow off or on; the line below the map says which. The setting stays in the battery memory
(`$7EE1`), one for all slots.

## How it works
`sh tools/routes/run.sh arrows <folder> write` makes `src/arrowdata.inc`. `tools/routes/field.cpp` explores a stage from its start (docs/ROUTES.md), then works back from the goal: for every place
on the ground the direction of the next 80 pixels, up or down beside a passage that is on the way. A room has 4 x 4 parts of 64 x 60 pixels; a part gets the direction most of its ground has.
22 ways (goals and the way back in eight maps), 404 different patterns: 4,832 bytes, packed 2,228. Egypt's outside is one straight road and needs no table.

The packed bits lie in five stretches of the ROM that no graphics list, tile set or animation loads (bank 13 `$9F90`, `$A3C0`; bank 12 `$B640`; bank 8 `$8D50`; bank 3 `$A25B`).
`src/unpack1.s` unpacks them to the battery memory (`$6C00-$7EDF`), 0.6 seconds, only when they are not there yet: a mark and a sum tell. At later starts the check takes 3 pictures.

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
| bank 13 `$A540`; bank 1 `$B4F0`, bank 5 `$BA1E` | code (`src/arrow13.s`); unpacker (runs at `$6200`) |
| battery memory `$6800-` | the code runs here: it is needed in every step and reads two banks. The title copies it |
| battery memory `$6C00-7EE0` | tables, drawing, patterns, mark |
| `$603C-603F` | loaded shape, direction shown, direction, last direction found |
| sprites `$07F0-07FF` | the last four places of the list |
| tiles `$58-5B` | one of three shapes at a time (up, right, up and right; the rest by mirroring) |

The tiles: every picture of the game was drawn by its own code (`test` of 2026-12-27): `$58-5B` belong to four single sparks (pictures `$94-97`) of an object that goes with a
stronger enemy. In Kazakh they were never seen. If a spark there ever looks like a piece of the arrow, this is why.

A new shape goes through the game's own 64 bytes at `$05C0`, which moving background pictures use too. It is put there only when nobody waits for that buffer and the step is in
time. When a file appears the game loads eight tiles of its own, the last four of them over the arrow, and never shows those. The arrow sees that at `$EA/$EB` (its own loads
have `$40` more in the address, which the picture chip ignores) and loads itself again. Build 6 did neither: blue bits instead of the arrow.

A step costs 334 cycles more (1.1 % of a picture), every 8th step up to 1,755. The arrow turns when the same direction is found twice, 8 steps apart.

## Tested
`test/arrow_sim.py`: the unpacker (also with damaged data), then every way, room and part, 14 states of the story in 10 stages, all drawings, loading, and all the times it must not be there. In the emulator `test/arrow.lua`,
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

Build 9 (`8BBDD149`), `test/arrowall.lua`: in all nine stages with an arrow or a way back a robot walked, jumped and opened the menus; the picture chip's own sprite list and tiles
were compared with the drawing: no wrong picture in any stage. The switch works in all nine. The arrow blinks when more than 8 sprites share a line.

**Not tested in the emulator yet:** following the arrow through the other countries, to file 3, key 4 and the bosses; real hardware.
