# Strider - Enhanced (NES)

A patch for **Strider (USA)**, NES, Capcom 1989. It changes the original 6502 code; it is not a remake.
You need your own dump of the original cartridge. No game data are included.

**So far: jumping, the triangle jump, collision (build 1), speed (build 2), sword and camera (build 3), pause menu
(build 4), picture and more speed (builds 5 to 12).** Walking speed,
jump heights, Strider's pictures and animations, damage, levels, enemies, passwords and the cartridge type are as in the original.

## AI disclosure

What this project adds was written with Claude, an AI model from Anthropic, under the maintainer's supervision.

## Two versions
- **Strider - Enhanced**: the original cartridge type, passwords as before.
- **Strider - Enhanced Plus**: the same game with three save slots, autosave and a map (needs battery memory: a new file for emulators and flash cartridges).

## Install
1. `python tools/rom.py check "your Strider.nes"`
2. `python tools/rom.py apply "your Strider.nes" "Strider - Enhanced.bps" "Strider - Enhanced.nes"`

For the version with save slots use `Strider - Enhanced Plus.bps` and `Strider - Enhanced Plus.nes` in step 2.

Any BPS patcher works too, if your dump has the NES 2.0 header (CRC32 `8DC1712B`). `rom.py` accepts both header styles.
Expected game data without the header: 262,144 bytes, CRC32 `02EE3706`.

## Save slots (Enhanced Plus)
- **Title:** left and right choose slot 1, 2 or 3. GAME START goes on from that slot, or begins a new game if it is empty.
- **Autosave:** every file, key, boot and level, and every file analysed, is saved at once. There is nothing to press.
- **Going on:** you start at the Blue Dragon with everything you have collected, as with a password. The place inside a stage is not kept.
- **Erase:** hold Select for two seconds. ERASING appears after one second; let go to keep the slot.
- **Passwords** still work. Choose an empty slot first: once a password is accepted, its game **replaces** what is in the slot shown.
- Emulators keep the slots in their save file (`.srm` or `.sav`) and often write it only when the game is closed. Close the game through the
  menu before switching the device off. Loading an old save state also brings back the slots as they were then.

Details: `docs/SAVING.md`.

## Map (Enhanced Plus)
Open the pause menu (Select) and press **Start**. A, B, Select or Start goes back; Up or Down turns the arrow on or off.
- The map shows the rooms you have visited, with their real walls. Your room is white and an arrow points at you.
- Every save slot remembers its own rooms. Slots from Enhanced Plus build 1 go on with an empty map.
- With many rooms the map takes up to about a second to appear. Keys, files and doors are not marked.

Details: `docs/MAP.md`.

## Arrow to the next goal (Enhanced Plus)
A white arrow beside H and E shows the way to the next goal, always along the real way. On a pipe an arrow down or up means: go through it.
It works in every country. There is none in the ship and in the Red Dragon.
When a file has to be analysed, or the next goal is in another country, it leads back to the ship: to the place where you landed. **Jump there** and you are in the Blue Dragon.

**Switch it off or on:** pause menu (Select), then Start for the map, then **Up or Down**. The line below the map says ARROW ON or ARROW OFF.
The choice is kept, one for all save slots.

Details: `docs/ARROW.md`.

## The triangle jump
Jump at a wall, then press away from it and A. The order no longer matters: A counts up to 5 frames early.
As in the original, you cannot jump twice in a row in the same direction, so one wall alone cannot be climbed.

## Builds (the file names never change)
**Enhanced Plus**
| Build | Date | CRC32 | Changes |
|---|---|---|---|
| 9 | 2026-12-30 | `8BBDD149` | the arrow works in every country and can be switched off on the map page; fixed: with key 3 in Kazakh it led to a wrong room instead of the boss (builds 6 to 8); fixed: one swing could hit a boss twice (builds 1 to 8); the title is the game's own picture again, without the ribbon |
| 8 | 2026-12-29 | `0DA67054` | the N and A of the ENHANCED ribbon are as thick as its other letters; nothing else changed |
| 7 | 2026-12-28 | `0CC4B7BB` | fixed: frozen figures while attacking, invisible speeches (as in Enhanced build 15); arrow: on the spike floor too, back to the ship, clearer when climbing and falling |
| 6 | 2026-12-27 | `510A088E` | trial: an arrow to the next goal, in Kazakh only |
| 5 | 2026-12-27 | `11918219` | next goal corrected, as in Enhanced build 14; map: the Red Dragon added, stage 8 is Los Angeles, magnet walls are drawn |
| 4 | 2026-12-27 | `8188BE9E` | ENHANCED ribbon on the title |
| 3 | 2026-12-27 | `1EA7622D` | wrong colours fixed, as in Enhanced build 12 |
| 2 | 2026-12-27 | `90A8FF10` | a map of the visited rooms in the pause menu |
| 1 | 2026-12-27 | `0FC4DE4B` | build 11 of Enhanced with three save slots and autosave |

**Enhanced**
| Build | Date | CRC32 | Changes |
|---|---|---|---|
| 17 | 2026-12-30 | `ABBCFBB0` | fixed: one swing could hit a boss twice (a fault of builds 3 to 16, not of the original); the title is the game's own picture again, without the ribbon |
| 16 | 2026-12-29 | `B3514A94` | the N and A of the ENHANCED ribbon are as thick as its other letters; nothing else changed |
| 15 | 2026-12-28 | `B2338D7B` | fixed: figures and camera froze for up to a third of a second while attacking without a pause; the texts of speeches inside a stage were invisible (faults of our earlier builds, not of the original). Needs 8 KB of cartridge memory, named in the header |
| 14 | 2026-12-27 | `4AD73A44` | pause menu: the next goal in the right order and place, with the boots you need |
| 13 | 2026-12-27 | `F00A5FA9` | ENHANCED ribbon on the title |
| 12 | 2026-12-27 | `C0E57674` | fixed: after a drop the last 16 lines of a room could keep wrong colours, for example a grey band across the golden pipe in Kazakh (a fault of builds 5 to 11, not of the original) |
| 11 | 2026-12-27 | `4EEAEB49` | a little faster everywhere; the second controller, which the game never used, is not read any more |
| 10 | 2026-12-27 | `A5CE41FE` | no more judder in crowded places: the background moves only together with the sprites (`docs/GRAPHICS.md`) |
| 9 | 2026-12-27 | `C663F976` | the second stage with its two lowest rows of the map is much smoother; sprites a little faster; a robot has played every stage for a minute |
| 8 | 2026-12-27 | `D3FA9DD6` | turning round while running costs much less; the edge of the screen follows sooner when the camera changes direction |
| 7 | 2026-12-27 | `5AA41EF1` | sprites are drawn faster; colours at the edge of the screen change at the right moment; picture checked at the start of every stage |
| 6 | 2026-12-27 | `425A4518` | the map scrolls at half the cost, above all up and down and after turning round (`docs/PERFORMANCE.md`) |
| 5 | 2026-12-27 | `2AD9933F` | no strip of garbage and no wrong colours at the top of the screen; less flicker of Strider, sword and enemies; fewer dropped frames (`docs/GRAPHICS.md`, `docs/PERFORMANCE.md`) |
| 4 | 2026-12-27 | `E87923EA` | pause menu: next goal, the cursor remembers the last trick, B closes it, opens sooner (`docs/MENU.md`) |
| 3 | 2026-12-27 | `27ED74DB` | the sword hits where and while the blade is drawn, also in low tunnels; B is remembered during a swing; the camera shows more ahead (`docs/COMBAT.md`). Fixed: a jump press could be lost while the screen was scrolling (builds 1 and 2) |
| 2 | 2026-12-26 | `739373DD` | much less lag: faster drawing, controller reading, map checks and scrolling (`docs/PERFORMANCE.md`) |
| 1 | 2026-12-26 | `9F6182B1` | walls no longer end a jump; triangle jump; jump buffer; no shaking at walls, ceilings and slopes |

## The next goal
The pause menu (Select) shows where to go and what for, for example `TO EGYPT`, `AQUA BOOTS`. For a file you hold but have not analysed it says `BLUE DRAGON`,
`ANALYZE FILE 1`. The order was worked out from the game's own data (`docs/ROUTES.md`); it has not been played through yet.

## Measured (first stage, `docs/baseline`)
| | Original | Enhanced |
|---|---|---|
| Jump while pushing against a wall | 13 px high | full height (63 px, or up to the ceiling) |
| Pushing against a wall | moves back and forth by 3.5 px | still |
| A pressed 1 to 5 frames before landing | ignored | jumps |
| Triangle jump, 120 timings | 28 work | 78 work; 30 of the others turn away before reaching the wall |
| Under a low ceiling | rattles against it | glides; air time 34 frames instead of 31 |
| Changes of direction on four slope runs | 18 | 0 |
| CPU time, standing | 21,436 cycles per frame | 17,012 |
| Frames dropped, five mixed runs (4,345 frames) | 91 | 1 |
| Pictures with background and sprites of different game steps, first stage / stage 1 (2,505 each) | 603 / 699 | 42 / 4 |
| Game steps too long for one frame, a robot playing with many enemies: first stage | 1,218 of 3,007 | 153 of 3,008 |
| Stage 1 | 1,254 of 3,008 | 212 of 3,008 |
| Stage 2 | 650 of 3,008 | 73 of 3,008 |
| Pictures with wrong tiles at the top, standing and walking (626) | all | 0 |
| Lines of sprites lost to the limit of 8, two runs: Strider / enemies and others | 503 / 1,367 | 211 / 655 |
| Sword swings that hit, 108 positions | 28 | 70 |

## Known limits
- While the camera moves up or down, a row of 8 lines at the edge of the screen can be wrong for a moment; after quick changes of
  direction the colours of the last 16 lines can follow a few frames late.
- After the speech in stage 9 the camera stands between two rows: 2 lines at the top stay wrong and the last 6 have dull colours
  (the original shows a strip of 6 wrong lines there).
- Not a steady 60 frames everywhere: with 45 to 56 sprites on the screen about 2 to 7 steps in 100 still take longer than one frame, most of
  them by less than a tenth.
- The sword now gives way to enemies in every other picture where they overlap; before, the enemy was missing for the whole swing.

## Not tested yet
Playing any stage from start to end. In the other stages a robot pressed buttons at random for about a minute each (no wrong picture, no stop). The fights with the bosses of
Kazakh, China and Africa, Matic and two places of the Red Dragon were started beside the original and look alike for 15 seconds or more, but no boss was beaten. Because the
sword answers every press, a boss takes damage faster than in the original. Climbing, moving platforms, water, the aimed sword and the thrown Cipher, passwords and the ending; saving after a file or key was really picked up (the tests set the progress in memory); real hardware.

## Compatibility
Both versions were tested in Mesen, Nestopia, FCEUX and Mednafen: `docs/COMPATIBILITY.md`. Not tested on a real console.

## Build it yourself
Put your ROM (with the standard header, see `rom.py`) at `rom/strider.nes`; run `./build.sh`, or `./build.sh plus` for the save slots (needs cc65 and Python 3).
`test/phys_all.sh "build/u/Strider - Enhanced.nes" enh` runs the measurements (needs a headless Mesen).

## Credits
- Strider is by Capcom. This project makes no claim to the game or its data.
- [Displaced Gamers](https://www.thetvdb.com/series/displaced-gamers/episodes/10023662), "The Physics Nightmare and Bizarre
  Jumping of Strider (NES)": their published Game Genie codes showed where the physics code is. None of their codes is used.
- Used, not included: cc65 (assembler), Flips (patches), and for the tests Mesen, Nestopia, FCEUX, Mednafen and QuickNES. Each keeps its own licence.
- All code in this project was built with Claude, from Anthropic, under the maintainer's supervision.
  What this project adds is licensed under PolyForm Noncommercial 1.0.0; see [LICENSE](LICENSE). The licence does not cover the game.
