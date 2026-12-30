# Compatibility

Enhanced build 12 (`C0E57674`) and Enhanced Plus build 3 (`1EA7622D`), 2026-12-27.
The builds after them (13 and 4) add only the ribbon on the title; they ran in Mesen.
Enhanced build 15 (cartridge memory is new) and Plus build 7 were tested again, with a fight that uses the spare sprite list: Mesen and Nestopia (both), FCEUX and Mednafen
(Enhanced), 2026-12-28. After the last corrections (speeches, arrow) both ran again in Mesen and Nestopia.
Enhanced build 16 (`B3514A94`) and Plus build 8 (`0DA67054`), 2026-12-29, differ from them only in the ribbon's letters: the title and the start of the first stage
ran in Mesen and, for the first time, in the QuickNES core. The tests below were not repeated.
Enhanced build 17 (`ABBCFBB0`) and Plus build 9 (`8BBDD149`), 2026-12-30: title, first stage, sword, bosses and, in Plus, the arrow in nine stages in Mesen; start, walk, sword,
menu and map in QuickNES with all memory at `$FF`. Nestopia, FCEUX and Mednafen were not repeated.
Only what is marked "tested" was run. Everything else is an expectation from the data below, not a result.

## Emulators
| Emulator | Enhanced | Enhanced Plus | How |
|---|---|---|---|
| Mesen 2 core (headless test program) | tested | tested, with a restart | all project tests; all ten stages started, map opened in each |
| Nestopia UE 1.53.2 (libretro core) | tested | tested, with a restart | common test plan |
| FCEUX 2.6.5 | tested | tested, with a restart | common test plan |
| Mednafen 1.32.1 | tested | tested, with a restart | keys typed by the clock, checked by pictures and the save file |
| Mesen core in RetroArch on the Steam Deck | played by the user | played by the user | first stage; a report of slowdown at the lightning could not be reproduced (below) |
| QuickNES (libretro core `ebe10a0`, without RetroArch) | first stage only | first stage only | title, new game, first stage: walk, sword, pause menu, map (Plus); 246 steps in 246 pictures |
| RetroArch: FCEUmm, Mesen on a PC; Android emulators | not tested | not tested | |

The common test plan: title, new game, first stage, walk, jump, pause menu, back to the stage. Plus also: choosing a slot, the save after a change of
progress (set in memory), the map, and after a new start of the emulator the slot on the title and the progress in the game.

## Settings
| | Enhanced | Enhanced Plus |
|---|---|---|
| Memory at power on: zero | tested | tested |
| Memory at power on: random, all `$FF` (Nestopia) | tested | tested |
| Memory at power on: all `$FF` (QuickNES, 2026-12-30; builds 16, 17, Plus 8, Plus 9) | title, start, walk, sword, menu | the same and the map |
| PAL console (Nestopia) | tested | tested |

On a PAL console the game runs at 50 pictures per second instead of 60, so it is slower, as the original is. The files are marked NTSC.

## Cartridge hardware
| | Enhanced | Enhanced Plus |
|---|---|---|
| Board | MMC1, 256 KB PRG-ROM, 8 KB CHR-RAM and, since build 15, 8 KB of ordinary memory (SNROM type without battery) | the same with 8 KB of battery memory (SNROM type) |
| NES 2.0 header | byte 6 `$10`, byte 10 `$07` | byte 6 `$12`, byte 10 `$70` |
| Real console, flash cartridge | not tested | not tested |

What speaks for real hardware: official 6502 instructions only (the assembler is set to them); the reset code and the vectors are in every bank, as in the original;
the mapper is written the way the original does it, without two writes in a row; Plus sets the mapper register at power on that could switch the battery memory off;
nothing depends on the content of the memory at power on. What only a console can show: timing at the edge of the picture interrupt and the battery itself.

## Files
| | |
|---|---|
| Save file | 8,192 bytes, normally `.sav` or `.srm`. Mesen, Nestopia, FCEUX and Mednafen each wrote it in the same format. |
| Save states | belong to one build. After an update start from the title, not from an old state: it would go on with the old memory. |
| Slots | stay valid from Plus build to Plus build |
| Passwords | should work in both directions with the original: the code that makes and checks them is byte for byte the original's. Not tried with a real password |
| Patches | BPS, for the original with the header `4E 45 53 1A 10 00 10 08 00 00 00 07 00 00 00 01`; `tools/rom.py` accepts other header styles |

## Open: slowdown at the lightning (Kazakh)
A user felt a heavy slowdown on the Steam Deck when lightning strikes and thunder is heard. In Mesen the game keeps about 60 steps per second there on five
routes, also on the lower floor beside the golden pipe; the original drops to 48 to 56 per second at the same places (`test/lag.lua`). Cause not known yet.

## Not tested anywhere
A complete play-through, a boss beaten, the ending; a save after really picking up a file or key; Game Genie codes for the original (they aim at code that has moved).
