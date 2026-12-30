# Scope

Two builds from one source:

| | Classic Enhanced | Enhanced Plus |
|---|---|---|
| Cartridge | original: MMC1, 256 KB PRG, 8 KB CHR-RAM, no save RAM | the same plus 8 KB battery-backed PRG-RAM |
| Gameplay fixes, performance, combat, camera, menus | yes | yes |
| Passwords | yes, original format | yes, original format |
| Save slots and autosave | not possible (no save memory) | **required** (confirmed by the user 2026-12-26) |

## Saving (Enhanced Plus)
- Three save slots, chosen from the title screen.
- Autosave, so progress is kept without the player doing anything. The brief names the Blue Dragon as
  a save point; other safe points are to be proposed once the progression code is mapped.
- Each slot has a checksum and a second copy, so a power cut during a save cannot destroy progress.
- What is saved: level, health and energy maximums, tricks, items, keys, discs, stages open, mission state.

### Found in the code (2026-12-27)
- Progress is five bytes: `$048B` level, `$048C` keys, `$048D` skills and boots, `$048E` files held, `$048F` files analysed. The password holds the same five
  (`$B287-$B2B0`, bank 1), checks them (`$B301-$B315`) and goes on at `$B317`: sounds, `$C046`, `$9957` (health and energy for the level),
  `jmp $AC59` (the Blue Dragon). A slot is loaded the same way. Like a password it does not keep the place inside a stage.
- Changes: files and keys `$AD79` (bank 14), boss keys and level `$F795-$F82E`, boots `$E79C`, analysing `$AE88` (bank 1), `$B170` (bank 3).
- Title: text `$8762` (bank 7, ASCII, `FE lo hi` = place), drawn by `$87CE`; its menu starts at `$C6DC` (bank 15).
- Room: bank 5 `$BEBC-$BFDF` (292 bytes), bank 3 about 120 bytes, bank 9 `$BF40` (160). The fixed bank has only gaps of up to 10 bytes; `stepEnd` can grow by 10.
- `$C12D` leaves bit 4 of the MMC1 bank register 0, so the save memory at `$6000` stays switched on.

The result is described in `docs/SAVING.md`.

## Order of work
1. Jumping, triangle jump, collision (first patch, nothing else in it)
2. Performance  3. Combat and camera  4. Menus  5. Saving (started 2026-12-27; steps 1 to 4 end with build 11)

## Asked by the user 2026-12-27, after the other enhancements: an arrow to the next goal
Reference: the pointer at the top of the screen in Spider-Man and the X-Men in Arcade's Revenge (SNES). Reason: the game gives very little information and is hard to
follow. To work out before building: the place of every file, key and boss (object lists, bank 3 `$8000`); the way there room by room (doors, map triggers `$9F51`, lifts), because an
arrow straight at the goal would often point into a wall; when the way leads to another country or to the Blue Dragon; an option to switch it off; sprites
and time per step in crowded rooms (the fixed bank is full, 8 sprites per line).

### The reference, looked at 2026-12-27 (Arcade's Revenge, first Spider-Man stage; nothing of it is used)
White arrow, 16 x 16, at the top beside the lives, 8 directions, turns at once with every step. It points in a straight line at the next target; the targets have a
fixed order (a later one can already be seen, the arrow still shows the first). Touching a target: it disappears, 100 points, the arrow goes away for a
moment and then points at the next one. Beside it a short SPIDER-SENSE signal (a line of text, the head glows) from time to time.

### For Strider
The same look and feel, our own drawing beside H and E, but along the real way instead of a straight line. Order of the goals: as in the pause menu. Data:
`tools/places.py`. First trial for Kazakh: walls + passages give a sound way to file 1 (rooms 0,3 > 3,3 > the golden pipe > 3,4 > 3,5 > 4,5 > 4,4 > 4,3, start and passages included).
Files 2, 3 and key 4 need gravity and jump height (63 px) and the doors in the calculation: without them the way goes through the sky.
