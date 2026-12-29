# Saving (Enhanced Plus)

A separate ROM, `Strider - Enhanced Plus.nes` (`./build.sh plus`), from the same source. Without `plus` the classic ROM comes out unchanged.

**What is kept:** the five bytes the password holds too: level, keys, skills and boots, files found, files analysed (`$048B-$048F`).
A slot goes on at the Blue Dragon with all of them. The place inside a stage is not kept.

**Title:** left and right choose one of three slots. GAME START goes on from the slot, or begins a new game in an empty one. Select held for two
seconds erases the slot (ERASING shows after one second; letting go stops it). The slot shown last is remembered.

**Autosave:** after every step the sum of the five bytes is compared with the one of the last save; a difference is written at once, also in the
Blue Dragon. A game by PASSWORD belongs to the chosen slot **from the moment the password is accepted** and replaces what was in it.

**Safety:** two copies per slot, each with a mark, a number, the five bytes and a checksum. A save goes into the older copy; its mark is removed first and
written last. `test/save_sim.py` cuts the power after every single write, damages every bit of a copy and erases with cuts: a slot always gives back one whole state.
Random memory at the very first start is taken for a save with a chance of about 1 in 11,000.

## Memory
| Address | |
|---|---|
| `$6000 + slot x 16 + copy x 8` | mark `$53`, number, five bytes, checksum |
| `$6030-6035`, `$6040-604E` | work space of the title, slot shown last (`$6031`), text for the picture interrupt |
| `$04FC`, `$04FD` | saving on/off, sum at the last save |

## Code
| Where | |
|---|---|
| bank 5 `$BEBC`, `$A530` | `save5.s`, `map5.s`: slots, load, save, erase, input of the title |
| bank 2 `$BF24` | `save2.s`: cursor and slot line |
| bank 5 | `title5.s`: the title begins |
| fixed `$C5DA-$C6A5` | `save15.s`: calls, `checkSave`; the title's own code there was shortened |
| fixed `$C0B8` | clears the MMC1 register at `$A000`: its bit 4 would switch the battery memory off on SNROM boards |
| bank 1 `$B326`, `$9D70` | password accepted |

Header: battery bit in byte 6, 8 KB of battery memory in byte 10 (NES 2.0). Board: SNROM, as the original's plus battery.
A step in play costs about 90 cycles more (0.3 % of a picture), every 8th step about 240 with the map's notes; a save about 850 cycles once. A robot playing the first stage dropped 30 pictures with and without it.

## Tested
`test/save_sim.py` (simulator) and `test/saves.lua` (emulator, two separate starts): slots, new game, autosave, going on after a restart, a stage from a slot,
game over, password, erasing, the title left alone. The progress was set in memory; no file or key was picked up by playing.
