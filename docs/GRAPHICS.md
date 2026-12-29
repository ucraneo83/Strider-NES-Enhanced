# Graphics

Build 5. Tested in the emulator (Mesen) in the first stage and the scenes before it.

## Garbage in the top rows
The NES screen memory holds exactly 30 rows of tiles, as many as the screen shows. The original loaded the row below
the screen as soon as the camera reached a multiple of 8. That row took the place of the top row, which was still visible.

- The loaded rows are now always the 30 nearest ones (`scroll1.s`, `scroll15.s`, `scroll15b.s`).
- One colour byte is 32 lines high, so the top and the bottom of the screen can share one. The original put the two
  halves together at one of the three camera heights where that is needed, and at the others drew the bottom's
  colours over the top's (`$CAF3`, `$D3A7`). Now it is done at all of them.

- The scene before a stage leaves a scroll step in the list. The original carried it out when the stage had started, which drew
  the garbage right at the start. The list is emptied when a stage is loaded (`stageStart`).

In the game (`test/tiles.lua`, every visible tile against the level's map): standing and walking 626 pictures, wrong in the original 626,
now 0; colours wrong in 0 of 323. With the camera moving up and down at the speeds of jumps and falls: 521 of 685 pictures
wrong in the original, now 199, nearly all of them only in the edge row.

Random camera walks in the simulator (`test/scroll_walk.py`; 16 walks of 300 pictures in the first stage's map):
camera at rest: 0 pictures with wrong tiles, 0 with wrong colours. While the camera moves up or down, up to 6 lines
at the edge can still be wrong for a moment: there is no spare row to load ahead of time on this cartridge.

Every stage was started through the game's own loader (`test/stage.lua`: `$04B8` is the stage after the opening scene). The original has
wrong rows at the top in stages 0, 2, 3, 4, 7, 8, 9 and 10; the new build in none.

One colour covers 16 lines, a step of the map 8. While the first loaded row is the lower half of such 16 lines, the shared colour stays that
of the top of the screen (`NO_HALF` in `rows.s` and `scroll15.s`).

## Judder
When a step takes longer than a picture, the interrupt keeps the sprites it has (see Flicker), but the original took the camera as it was at that
moment: the background ran ahead of Strider and the enemies for one picture. Now the camera of a step is kept at its end (`keepCam`) and goes on
the screen in the same interrupt as the sprites of that step (`showCam` in `spriteCopy`).
`test/judder.lua`, a robot playing, 2,505 pictures: first stage 603 in the original, 227 in build 9, 42 in build 10 (one by more than 3 pixels);
stage 1 699, 323, 4. Title, briefing and scenes: 21 pictures the same as in build 9 (`test/intro.lua`).

## Flicker
1. **Half-built sprite list.** When the game needed longer than a picture, the interrupt copied the list while it was
   being written, and whatever was not in it yet disappeared for one picture. Now the last finished list stays
   (`spriteCopy`).
2. **Eight sprites on a line.** The NES shows no more. A sword swing takes 8 by itself, 11 while ducking, and the
   original drew the blade before Strider's body and the enemies last. Now his body is always first, and blade and
   enemies take turns to be next (`blade3.s`, `test/flicker.py`). The limit itself is the console's; what does not
   fit is now shown every other picture instead of not at all.

Emulators can lift the limit of 8 (RetroArch, Mesen core: Core Options, "Remove Sprite Limit").

## Animation
Strider's pictures, walk and jump are the original's. A redrawn head, a walk with moving arms and a jump with drawn-up legs were
tried with the arcade game as reference and turned down by the user (2026-12-27).

Colours for previews: the stages' sprite palettes start at `$FD20`. `$FD10` belongs to the pause menu.

## Colours of a room's last row (build 12)
At `$C9F2` the original did not send the colours of a row when `$A5` was 0 and the camera moved down: it moved on before loading, so these
colours belonged to the wrong place. Since the row is loaded first (`src/scroll15.s`), this rule dropped the right ones: lines 224 to 239 of a room
kept the colours of the room above after a drop. The rule is gone. `test/rest.lua` compares all colours and tiles whenever the camera rests: first stage
4 of 17 times wrong before, 0 of 17 now; stages 3, 4, 7 and 10: 0 of 43.

## The ENHANCED ribbon (build 13, Plus build 4)
Our own drawing (`assets/ribbon_letters.txt`, `tools/ribbon.py`) in the style of the Ultimate projects: rows 14 and 15 of the title, columns 4 to 15, in the
colours of the word STRIDER. 24 tiles the title does not use: `$7C-$89` and `$E3-$EC`. Code `src/title5.s` (bank 5 `$A530` or behind the map's), drawing
`$B680-$B7FF`. `test/ribbon_sim.py` compares every dot; the screens after the title are the same as before (in Enhanced the story begins one picture later).
Since build 16 and Plus build 8 every upright of the letters is 3 dots thick; before, those of N and A were thinner. Only this drawing changed (66 bytes, 87 dots on the title).
