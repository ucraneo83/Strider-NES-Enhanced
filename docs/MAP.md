# Map page (Enhanced Plus)

Pause menu (Select), then **Start**: a map of the place. Any of A, B, Select or Start goes back to the menu. The menu says `START: MAP`.
Up or Down turns the arrow to the next goal off or on (docs/ARROW.md).

- One room of the game (one screen) is 16 x 16 pixels. Its walls and platforms are the real ones, one pixel per 16 px tile.
- Only rooms Strider has been in are shown. The room he is in is white; a blinking arrow points at him.
- The rooms are remembered per save slot. A new game, an erased slot and a newly accepted password start with an empty map.
- Doors, keys and files are not marked: the pause menu names the next goal and its place.

## How it works
| Part | |
|---|---|
| `visit` (bank 5 `$A530-`) | every 8th step: place, room and position; not in menus, speeches and while a room changes |
| `mapMain` (bank 5 `$B300-`, runs at `$6200`) | copied into the battery memory when the map opens, because it reads the stage map from other banks |
| `tools/mapsets.py` | at build time, from the player's own ROM: which of a tile set's 64 tiles are at least half wall, slope or platform |
| bank 9 `$BF40`, bank 3 `$BF65` | these bits, the names |

A room: screen number from the stage's page table (`$A7`), its 8 x 8 blocks (`$CE`), their four tiles (`$CC`). One room per picture, so the music goes on.
Two rooms share four tiles, one in each bit plane, and the palette shows one of the two; so 72 rooms need only 144 tiles and the menu's letters stay loaded.
Stage 6 is the Red Dragon, stages 7 and 8 are Los Angeles. Most places use one tile set; Kazakh, Africa and Egypt have a second one for some rooms (`altRows`).

Free space used in bank 5: only the maps of stages 3, 4, 5 and 7 are in this bank; they end at `$A489` and `$B159`.

## Memory
`$6036-603B` position, `$6080` + slot x 80 + place x 8 + row: one bit per room (Egypt has a 9th row), last byte `$4D`. While the map is open:
code `$6200-`, walls `$6600`, one room `$6680`, colours `$66C0`.

## Tested
`test/map_sim.py`: all eight places with random rooms; every pixel, name, arrow and way back against a drawing made directly from the original's data.

`test/mappage.lua` (emulator): all ten stages: menu, map, menu again, stage again; screen and tiles are the same as without the map.
The rooms shown there were visited by walking a few steps, or switched on in memory; no stage has been played through with the map.
