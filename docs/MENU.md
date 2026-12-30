# Pause menu

Select opens it. Changes:
- **Next goal** in the box on the left that starts empty (rows 12 and 13). The two skills the game writes there later,
  SLIDE IN and PLASMA ARROW, moved to its last two rows. For a file to be analysed it says BLUE DRAGON.
- The cursor starts on the trick used last (`$0567`), not always on the empty line above FIRE.
- B closes the menu too, not only Select.
- It takes buttons 69 pictures after Select instead of 95 (`$A793`).

Everything else on the screen is the same: `test/menu_sim.py` draws the screen of both ROMs in a small 6502
simulator for all ten levels and compares every cell.

## Where the game keeps things
From the object lists (bank 3, `$8000`: stage, map page, 13 bytes per object), the pickup code (`$F7B1`, bank 14
`$AD79`) and the doors (kind `$0F`, `$01`; the last byte & 7 is the key).

| | Place | Behind a door with |
|---|---|---|
| File 1, file 2 | Kazakh | key 1 (always held) |
| Key 2 | Egypt | |
| File 3, key 4 | Kazakh, upper floors | key 2 |
| File 4, key 5 | Japan | |
| Key 3 | China, from the boss | key 4 |
| File 5 | Kazakh, from the boss | key 3 |
| File 6 | Africa, from the boss | |
| | a door in Los Angeles or Japan, one in Australia | key 5 |

Files open places when they are analysed at the Blue Dragon (`$AD2A`): 1 Australia, 2 Egypt, 3 Japan, 4 China,
5 Africa, 6 Los Angeles. Beating Matic (`$048C` bit 0) opens the Red Dragon.

## The goal shown
Two lines: the place and the thing, for example `TO CHINA`, `MAGNET BOOTS`. A file that is held but not analysed comes first (`BLUE DRAGON`, `ANALYZE FILE n`). The order is the
one in `docs/ROUTES.md` (`src/goal5.s`). Builds 4 to 13 had it partly wrong: key 4 before the magnet boots, key 5 in Japan, Matic in Los Angeles, no boots at all.

## Room
The frame of the screen was stored cell by cell (305 bytes) and the level numbers as finished texts for all ten
levels (208 bytes). Both are now worked out, which made the room for the goal.

## Map
Built for Enhanced Plus: `docs/MAP.md`.
