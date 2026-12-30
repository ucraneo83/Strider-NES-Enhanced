# Combat and camera

## The sword
What the original does (measured, first stage):
- A swing counts `$0542` from 1 to 8. The blade is drawn in steps 2 to 7.
- The enemies look for a single point (`$0550/51`): 24 px ahead, level with the top of the head. It exists only
  in steps 2 and 3, and never under a low roof, where he is also drawn standing up into the ceiling.
- So anything lower than 46 px cannot be hit standing, and anything lower than 24 px not at all.
- A press of B during a swing is lost.

What changed:
- The point becomes a box over the drawn blade (26 px down, 8 px longer to both sides) during steps 2 to 7, also
  under a low roof. One swing hits an enemy once.
- B counts for 6 frames.
- Every swing has a number (`$04F6`) and a figure remembers the one that hit him last (byte `+38`, which the game never uses).
  Needed because of the bosses: an enemy that was hit ignores the sword while `+16` counts down from 10, but a boss counts
  twice in every step. The longer blade therefore hit him twice in one swing (Enhanced 3 to 16, Plus 1 to 8). China's
  boss, the same buttons for 1260 pictures: 20 hits before the fix, 15 after it, 7 in the original, where every second
  press of B is lost. Shots and sliding are not changed.
- Not changed: damage, enemy health and behaviour, the aimed sword (Up), the sword while climbing or sliding, the
  thrown Cipher.

| 36 swings each (standing, ducking, falling; 8 to 56 px away) | Original | Build 3 |
|---|---|---|
| Tall enemy, 64 px | 16 | 30 |
| Low enemy, 32 px | 12 | 30 |
| Tiny enemy, 16 px | 0 | 10 |

The box of an enemy is a size class (`$021A` & 7, table `$EADA`: height, half width).

## Strider's own box
Checked and left alone: it uses his real height (46 px, ducking 24, sliding and hanging 16).

## Camera
The camera follows from screen column `$88` to the right and `$78` to the left (original `$90` and `$70`): 120 px
visible ahead both ways instead of 113, and it follows a turn sooner. Without any slack it would show 128 px, but scroll on
every small turn and drop more pictures (38 against 20 in four runs). A normal jump does not move the camera, in the
original either.

## Fixed from builds 1 and 2
A press of A was lost when it fell on a frame in which the game skips movement because the screen update is still
busy: the button memory was not kept on that path (`$83BD`). It is now called from both paths.
