# Performance

The NES has 29,780 CPU cycles per picture. The original uses 21,000 to 25,000 in quiet scenes and about all of
them while the screen scrolls with enemies on it. When it runs over, a picture is dropped, and if the screen
update is still waiting, the player's whole movement is skipped for that game frame (`$83B8`). That is the
stutter while walking.

## What was slow and what changed
Cycles per call, average over random states (`test/equal.py`).

| Routine | Original | Now | Why it was slow |
|---|---|---|---|
| Controllers, `$C386` | 777 | 440 | every pad was read twice, once per data line |
| Hiding unused sprites, `$C81A` | 413 | 199 | one sprite at a time |
| Map triggers, `$9D6A` | 581 | 263 | every entry checked in full, also those on other map pages |
| Drawing an object, `$EEE4` | 4,248 | 3,265 | object position fetched again for each sprite, detours through subroutines |
| Building a map column, `$D872` | 2,939 | 2,605 | block address worked out in two routines |
| Tile look-up, `$DFB8` | 508 | 484 | chains of jumps to switch banks (two switches per look-up remain) |

Not touched: sound, enemy behaviour, the order of work in a frame, and what is sent to the picture chip.

## Proof that only time changed
1. `test/equal.py` runs the old and the new routine on the same random memory in a small 6502 simulator and
   compares registers, all RAM and the bank.
2. `test/lock.lua` plays the original and a build with only the speed changes (`DEFS="-D NO_PHYSICS" ./build.sh`)
   with the same buttons and compares all game memory and all sprites after every game frame. Both get extra CPU
   time (`OVERCLOCK`), because after a dropped picture two versions legitimately differ.

Both checks were also run on a ROM with one deliberately wrong byte, to see that they fail.

## Result in the game (first stage; same scripted buttons)
| | Original | Build 1 | Build 2 |
|---|---|---|---|
| Pictures dropped, five mixed runs (about 4,400 pictures) | 105 | 115 | 25 |
| Frames without movement while walking and scrolling (2 x 150) | 31 | 33 | 4 |
| Distance walked in the same time (2 x 150) | 396 px | 393 px | 441 px |
| Cycles per frame, standing | 21,295 | 21,394 | 18,409 |
| Cycles per frame, walking | 22,578 | 22,677 | 19,872 |

Walking speed itself is unchanged (1.5 px per frame); the extra distance is the stutter that is gone.
Speed-only build against the original: 863, 905 and 932 game frames in a row, identical in all game memory and sprites.

## Build 5
Tile look-ups remember the last 16 cells (`tilecache_a.s`): 76 of 100 look-ups in play are answered from memory, all of them right
(`test/cache.lua` checks each one against the map). Drawing the six kinds of pictures shares one routine.

| | Original | Build 5 |
|---|---|---|
| Cycles per frame, standing | 21,436 | 17,012 |
| Pictures dropped, five mixed runs (4,345) | 91 | 11 |
| Pictures dropped, walking on level ground (150) | 4 | 2 |
| Pictures dropped, walking while the camera moves up or down (150) | 18 | 20 |

## Build 6: rows and columns of the map
The original expanded the blocks of two screens for each half of the screen memory, used one of the two, went through two buffers and
looked every block up again for its colours. `rows.s` puts the blocks straight into the output, colours included.
`test/rows.py` runs build 5 and the new code through the same random scrolling in the maps of all 11 stages: the same memory and
the same screen after each of 3,290 steps.

| Cycles for one step | Build 5 | New |
|---|---|---|
| Up or down | 11,100 | 5,500 |
| Sideways, ordinary | 8,700 | 4,400 |
| Sideways after turning round (colours of two whole screens) | up to 29,900 | up to 17,200 |

In the emulator, with extra CPU time (`OVERCLOCK=300`) so that all versions go through the same game steps (`test/fair.lua`; build 5 and 6 end
with the same path code). Steps that need more than one picture (29,780 cycles):

| | Original | Build 5 | Build 6 |
|---|---|---|---|
| Walking while the camera moves up and down | 95 of 102 | 88 of 101 | 19 of 101 |
| Walking on level ground | 96 of 199 | 34 of 200 | 12 of 200 |
| Mixed play | 11 of 200 | 8 of 200 | 6 of 200 |
| Pictures dropped at normal speed, five mixed runs (4,345) | 91 | 11 | 3 |

A plain count of dropped pictures misleads in the first case: the faster version gets further and meets other enemies.

## Build 7: drawing grids of sprites
In crowded steps 15 of 42 places of the sprite grids are empty, and the position was worked out for each of them, and from the start for
every sprite. Now empty places are found first and the position goes on in steps of 8 (`speed_high.s`, `gridStart` in `rows.s`).
4,175 -> 2,722 cycles for an average object; the same sprites in 1,500 random drawings (`test/equal.py`).
Recolouring a screen after turning round skips repeated blocks.

| Steps longer than a picture (`test/fair.lua`, same path code as build 6) | Original | Build 6 | Build 7 |
|---|---|---|---|
| Camera up and down | 95 of 102 | 19 of 101 | 8 of 101 |
| Level ground | 96 of 199 | 12 of 200 | 5 of 200 |
| Mixed play | 11 of 200 | 6 of 200 | 3 of 200 |
| Stage 7 | 69 of 259 | 13 of 260 | 9 of 260 |
| Pictures dropped at normal speed, five mixed runs (4,345) | 91 | 3 | 1 |

## Build 8: the last spikes
- Turning round: the colours of one column (8 bytes) instead of two whole screens. They are worked out as a whole only when the page changes
  sideways (`colsValid`, `colourColumn`, `columnBytes`).
- A block of the map equal to the one before is copied (`sameBlock`); 26 to 60 of 100 are, depending on the stage.
- A step up right after a step down that is still waiting drops both (`addStep`), the same for left and right.
- The blade among the sprites is found without a call for every sprite.

`test/rows.py`: the same screen as build 7 after each of 2,940 steps in the maps of all stages; a step sideways 7,460 -> 5,640 cycles on average.

| `test/fair.lua`, steps longer than a picture | Original | Build 7 | Build 8 |
|---|---|---|---|
| Level ground | 96 of 199 | 5 of 200 | 6 of 200 |
| Mixed play | 11 of 200 | 3 of 200 | 1 of 200 |
| Stage 7 | 69 of 259 | 9 of 260 | 8 of 260 |
| Pictures dropped at normal speed, five mixed runs (4,345) | 91 | 1 | 1 |

Camera pushed up and down (`test/tiles.lua VERT=1`), pictures with a wrong edge row: 163 of 685 -> 115 of 685.
What is left: most of the slow steps miss the limit by less than 5 in 100, in crowded places; the exception is the change to the next page
sideways (up to 18,000 cycles for the colours of two screens), one picture at most.

## Build 9: long play, all stages
Short scripted runs were too kind. `test/soak.lua` is a robot that plays a stage with random buttons and full health; with `OVERCLOCK=300` every version
goes through as many game steps. Steps that need more than a picture, about 3,008 steps each:

| | Original | Build 8 | Build 9 |
|---|---|---|---|
| First stage (0) | 1,218 | 164 | 178 |
| Stage 1 | 1,254 | 590 | 246 |
| Stage 2 | 650 | 80 | 85 |

- The tile memory took levels for 8 pages high; they have up to 10. Everything in stage 1 (pages 8 and 9) was looked up again each time, 9.4 times a step.
- Sprite lists: 4,360 -> 2,759 cycles for an average object (all changes together); copying enemy tiles: 3 cycles less a byte.
- The versions do not meet exactly the same enemies, so differences of about 15 steps mean nothing.
- Counting pictures without a game step misleads here: 2 to 3 in 100 remain even with unlimited CPU time.
- Tried and dropped: a shorter way to choose the place in the tile memory (fewer hits, no gain); skipping bank switches to the same bank (only
  15 in 100 are, the test would cost as much).

What is left is the plain amount of work: 45 to 56 sprites, their enemies and the sound, 30,000 to 33,000 cycles in a picture of 29,780.

## Build 11: costs of every step
- The second pad is not read (`$48`, `$4A`, `$55`, `$5B`: nothing but the controller routine uses them, `test/pad2.lua`): about 240 cycles.
- The end of a new tile look-up is the same as of a remembered one: about 25 cycles each.
- Two counters of each sound channel: 62 cycles. `test/sound.py` starts every tune and effect in the simulator and compares all memory and all writes
  to the sound chip: 2,802 calls, 18,658 writes, no difference.

Slow steps in the robot runs: 178 -> 153 (first stage), 246 -> 212 (stage 1), 85 -> 73 (stage 2) of 3,008 each.

## Where it ends
After build 11 every look-up of five robot runs was recorded (`test/trace2.lua`, 9,000 steps in five stages) and other rules for the place in the tile
memory were tried on the recording (`test/rules.py`):

| Look-ups a step that need the slow way (of 9.6) | |
|---|---|
| Build 11 | 2.4 |
| The best of 108 rules | 2.1, and that rule costs about as much as it saves |
| 16 cells kept perfectly, 32 cells kept perfectly | about 1.5, about 1.3 |

A perfect memory would save about 270 cycles a step, less than 1 in 100. The fixed bank is full: no gap is longer than 10 bytes, so faster (longer) code
would have to go to another bank and pay for switching. What the slow steps consist of now (stage 1, 45 to 56 sprites): drawing sprites about
6,600 cycles, the enemies themselves about 8,000, look-ups 3,000, sound 2,600, bank switches 2,400. Fewer cycles from here means fewer sprites or
enemies that do less, which changes the game.

## Frozen figures (found by the user, corrected in Enhanced 15 / Plus 7)
The original sends its sprite list to the screen in every picture, finished or not (400 of 900 pictures: its flicker). Up to build 14 we sent it only when it was
finished. While the sword is used without a pause a step takes 25,000 to 30,000 cycles; once one is late, the next begin later in the picture and only slowly catch
up, so picture after picture fell into the building of the list: about 60 steps a second, but figures and camera stood still for up to 23 pictures.

Now a step that is late copies its finished list to `$7F00` (bank 13 `$9F10`, about 2,600 cycles, only then), and a picture that finds a half-built list shows the copy
(`spriteCopy`, `$04FE`). Both versions therefore need 8 KB of cartridge memory; Enhanced names it in its header (NES 2.0, not battery-backed).

`test/frozen.lua`, advancing and attacking without a pause in Kazakh, pictures whose sprites were not renewed:

| | pictures | not renewed | longest freeze | steps |
|---|---|---|---|---|
| Plus 6 | 1493 | 304 | 20 | 1487 |
| Plus 7 | 1500 | 41 | 1 | 1461 |
| Enhanced 14 | 1493 | 244 | 23 | 1492 |
| Enhanced 15 | 1000 | 27 | 1 | 986 |

The original makes 868 steps in 900 pictures there and shows 400 half-built lists. `test/spare.lua`: every copy shown is the last finished list, with the camera of its step.

**Invisible speeches.** A speech in a stage begins in the middle of a sprite list, which stays unfinished until it is over (`$FD` is not 0 at the end of the step). Builds 10 to 14 (Plus 1 to 6)
kept the old sprites and the old camera all that time, so the text was drawn where nobody saw it: black screen, a few white dots, waiting for A. Now such a step sends its list as
it is, as the original does. Found by the playthrough (`test/follow.lua`, `test/man.lua`: the man at file 2 in Kazakh).
