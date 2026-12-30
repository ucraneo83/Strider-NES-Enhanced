# Memory map and routines found so far

"Seen" = behaviour confirmed in the emulator. "Read" = from the code only.

## Cartridge
MMC1 (mapper 1), 256 KB PRG in 16 KB banks, 8 KB CHR-RAM, no save RAM. Bank 15 is fixed at `$C000`; the
others appear at `$8000`. `$C12D` switches banks (the game's bank numbers are the real number minus 8,
so `$F8` is bank 0). Every bank ends with a small reset stub at `$BFE0`.

## RAM
| Address | Meaning | |
|---|---|---|
| `$47` / `$49` | buttons held now / last frame (A 80, B 40, Up 08, Down 04, Left 02, Right 01) | seen |
| `$4B` / `$4C` | interrupt frame counter / frame being processed by the game | read |
| `$5A` | buttons newly pressed | seen |
| `$CB` | stage (0 = the first one) | seen |
| `$050E` | buttons held, with left+right together removed | seen |
| `$0507/08`, `$050A/0B` | player X and Y on the screen (fraction, pixel) | seen |
| `$0512/13`, `$0514/15` | X and Y speed (fraction, pixels per frame, signed) | seen |
| `$051B` | facing: 1 right, 2 left | seen |
| `$0527` | jump timer: counts down through the whole arc, 0 = no jump | seen |
| `$0528` | row of the jump table: 0, 3, 6 by momentum (3 also for the triangle jump), 9 special | seen |
| `$053A-3C`, `$053D-3F` | camera X and Y (fraction, pixel, page; a Y page has 240 lines) | seen |
| `$0540/41` | momentum left / right, up to `$78` | read |
| `$0545` | 0 free, 1 on a ceiling, 2 on a wall | read |
| `$054B` | head height above the feet (`$2E` standing) | seen |
| `$054C`, `$0553`, `$055A`, `$055E` | tile below, in front of the head, in front of the feet, at the feet | seen |
| `$054D/4E` | falling speed | read |
| `$056D` | direction of the last jump | seen |
| `$0569`, `$056B` | health, energy | read |
| `$048B` | level, from 0 | seen |
| `$0536` | selected trick for the thrown Cipher | read |
| `$0542` | swing: counts 1 to 8 | seen |
| `$0550/51` | sword position the enemies look at, 0 = none | seen |
| `$0563` | just hurt: counts down, no further damage | seen |
| `$0200-02FF` | four objects of 64 bytes: +0 active, +8/9 X, +B/C Y, +16 frames until it can be hit again, +1A size class, +1C damage, +27/28 screen position | seen |
| `$048C` | keys: bits 80 to 08 = 1 to 5; 01 = Matic beaten | seen |
| `$048D` | bit 0: slide; 80, 40, 20: boots | seen |
| `$048E`, `$048F` | files held and analysed: bits 80 to 04 = 1 to 6 | seen |
| `$04B7` | cursor of the pause menu | seen |
| `$0564-67` | **new**: A buffer, wall memory, B buffer, last trick | seen |

## Routines
| Address | What it does |
|---|---|
| `$C15E` (15) | main loop: one game frame, then waits for `$4B` to change |
| `$C33F` (15) | reads the pads |
| `$C8E9` -> `$DF1E` (15) | tile at the player, shifted 6 px towards the movement or the facing side |
| `$C904` -> `$DFB8` (15) | tile exactly at the player's X and Y |
| `$8AFA` (1) | movement of one frame; calls the ones below |
| `$94E4` | walking speed: 1.5 px per frame |
| `$96FD` | attack, jump start, triangle jump, jump arc (table `$99A0`) |
| `$9369` | what is in front of the head and the feet (14 px ahead) |
| `$8F02` | ceilings, falling, landing |
| `$9A1E` | adds the speed to the player or the camera |
| `$8D20` | puts the feet on the slope or the floor |
| `$A1ED` | pushes the player 4 px back out of a wall |

## Tiles
A stage is 8x8 pages of 256x240, each made of 32 px blocks, those of 16 px tiles, each with four
8 px collision cells. Cells: 0 free, 1 and 2 slopes, 3 solid, 7 lift tube, F platform.
`(tile & 3) = 3` counts as solid. `test/map.lua` and `tools/drawmap.py` draw a whole stage.

## Changed code (exact ranges: output of `build.sh`)
| Bank, address | Change |
|---|---|
| 1 `$884B`, `$88AE` | push out of a wall only when the body really is inside it |
| 1 `$8E1B-8E26` | stepping down onto a slope: use the direction of the slope below |
| 1 `$8F1D-8F6E` | in front of the head: tell a wall from a ceiling; helpers |
| 1 `$93A2-93CA` | touching a wall no longer ends the jump; helpers |
| 1 `$940C-9413` | head in a ceiling: glide along it |
| 1 `$97E6`, `$97FC-9864` | triangle jump, tile look-ups for slopes. `$9840` must stay an `RTS` |
| 1 `$9870-9878`, `$98E0` | jump button buffer |
| 1 `$A159`, `$A16E` | slopes use the tile under the middle of the player |
| 15 `$E6CA-E6FF`, `$E7EA-E82F`, `$FFAC-FFDF` | new helpers in unused space |
| 1 `$9D6A`, `$9E30-9E77`, `$9EDF` | speed: map triggers |
| 1 `$97CD`, 15 `$FF40-FF77` | one hit per swing (the second range was empty) |
| 15 `$C386-C3C5`, `$C81A-C833` | speed: controllers, hiding unused sprites |
| 15 `$D973-DA46`, `$DEC5-DEE5`, `$E943` | speed: map columns, tile look-up |
| 15 `$EEF0-EF65`, `$F005-F070` | speed: drawing sprites |
| 1 `$83BD`, `$8B00` | button memory, called from both paths |
| 1 `$95BE-95CD`, `$982D-983F` | B button memory (the first range was unused) |
| 1 `$9A8D`, `$9A98` | camera columns |
| 15 `$EA04-EA64`, `$DA2x` (`swordBox`) | the sword as a box |
| 15 `$EBEB-EC63` | when and where the sword exists |
| 1 `$A6E0-A703`, `$A761`, `$A794`, `$A7B4`, `$A88A` | pause menu |
| 1 `$A9E2-AAB1`, `$B4A2-B5D2` | pause menu: numbers, frame, goal (were stored screens) |
| 1 `$B3AA`, `$B3AF` | places of SLIDE IN and PLASMA ARROW |

`$0564-67`: the original only clears them at start-up (`$C3F6`), checked from power-on into the first stage.

## Tile memory and blade (build 5)

| Address | Use |
|---|---|
| `$0583-05A2`, `$05B5` | blade sprites waiting for the end of the sprite list, and their bytes; 0 when nothing waits |
| `$05B6` | the colours of both screens at `$0380-03FF` are complete (else only the column needed is worked out) |
| `$05B7-05BA`, `$05BB-05BE` | `$053B-053E` (camera) at the end of the last step; the same for the sprites on the screen |
| `$05A5-05B4`, `$0640-064F` | what the 16 remembered 8 px cells are (line and page column; pixel and page row); bit 7 of the shape marks page rows 8 to 15 |
| `$04F6`, `$04F7` | number of the swing (never 0); the swing an enemy is being tested against (0: a shot, or sliding) |
| `$0238`, `$0278`, `$02B8`, `$02F8` | per figure: the swing that hit him last |
| `$04E5-04F5` | their shapes; the last byte is for cells outside the level, which are never remembered |

The original never touches `$0582-05BF`, `$0640-064F` and `$04E5-04FF` in play (`test/ramuse.lua`, first stage). Between title and stage it draws `$058E-05A4` as a line of 23 empty
letters and needs zeros there (`$0582-058E` belong to its text screens). It does use `$0400-0460` (sound, by pointer, so
no instruction names it), `$0300-037F` (four objects of `$20` bytes, `$F131-F151`) and `$04A0-04C7` (an object).

The remembered cells are forgotten when the loader writes a tile type (`$DD82`), when the map changes without new tiles (`$CE92`, by way of
`$CF0E`) and when a stage is set up (`$CD37`). `$5E` is the bank in use; it is right whenever object code asks for a tile.
