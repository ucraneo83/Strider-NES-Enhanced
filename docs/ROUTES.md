# The way through the game

Worked out from the original's data, not from playing: walls, slopes, spikes and water of every stage, lift tubes and passages (bank 1 `$9F51`), doors and
items (object lists, bank 3 `$8000`; `tools/places.py`). `tools/routes/solve.cpp` moves Strider through them: walking, jumps of 63 px, the triangle jump, falling, tubes, and with the boots
magnet walls and water.

| | Where | Goal | Needs |
|---|---|---|---|
| 1, 2 | Kazakh | files 1 and 2 | |
| 3 | Egypt | aqua boots, room 0,4 | file 2 analysed |
| 4 | Egypt | key 2, room 4,6 | aqua boots (it lies behind water) |
| 5 | Kazakh | file 3, room 1,1 | key 2 |
| 6 | Japan | file 4, room 3,3 | file 3 analysed |
| 7 | China | magnet boots, room 7,0 | file 4 analysed |
| 8 | Kazakh | key 4, room 5,0 | magnet boots: along the outer wall to the roof |
| 9 | China | boss, key 3 | key 4 |
| 10 | Kazakh | boss, file 5 | key 3 |
| 11 | Africa | boss, file 6 | file 5 analysed, aqua boots |
| 12 | Los Angeles, second half (stage 8) | key 5, room 3,1 | file 6 analysed |
| 13 | Australia | Matic | key 5. The way out leads into the closed end of Africa's map |
| 14 | Red Dragon (stage 6) | the end | Matic beaten |

Not proven: that 13 is meant this way (the data also show a way from Africa's boss to Matic's room; its door has no key number), and the routes inside
Australia and the Red Dragon. The attack boots (China, room 4,7) are not needed by any route found.

## Tile kinds (`$DE85`, `$E032`)
3 wall, 1 and 2 slopes, 7 inside of a pipe (solid), F platform, D spikes; 9, A, B: slopes and walls that can be climbed with the magnet boots (`$048D` bit 6), otherwise 1, 2, 3;
E water: a floor with the aqua boots (bit 7).

## Everything reached (2026-12-30)
What was missing, all from the game code (`tools/routes`, run with `sh tools/routes/run.sh world <folder>`):
- **Pipes** are entered in a box of 32 x 32 pixels (`$9E30`): the first of a pair with Down, the second by a jump, bits 7 and 3 of the room by themselves. Several can be chained.
- **Platforms:** falls half a second after he steps on it (`$B9EC`, Africa), two that swing sideways (`$B8C3`, Africa and China), from wall to wall (`$BB03`, Africa shaft),
  a lift through six rooms (`$B76F`, China).
- **Bosses** have one routine, `$F559`; the fight begins when the camera stands at the edge of their room. The rooms noted before (Kazakh 5,6, China 3,1, Africa 5,4 and 6,6) were wrong: strong
  enemies and people.

| Boss | Fight in room | Drops (`$F83D`) |
|---|---|---|
| Kazakh | 1,7, reached from the right | file 5 |
| China | 3,7, from the left, behind the lift and the shaft | key 3 |
| Africa | 1,6, from the right | file 6 |
| Matic | Africa's map, 7,7, reached only through Australia | |
| Red Dragon | 0,0, 7,0 and 0,7 | |

Los Angeles leaves its first map (stage 7) by the pipe in room 1,7 and reaches key 5 in the second (stage 8). Australia ends in the pipe in room 1,6, over a stretch of spikes in 2,6. China's attack boots
(4,7) need the magnet boots. **Known fault of Plus builds 6 to 8:** in Kazakh with key 3 the arrow leads to room 5,6 instead of the boss in 1,7.

## Notes of 2026-12-27 and 28, answered above
## Correction (2026-12-27, later)
Tile kind 7, the inside of a pipe, is solid; the first version let Strider climb in it. Kazakh, Egypt, Japan, Africa and China's boss are still reached. **Not reached any more**, so their routes on the
first picture are doubtful: China's boots, Los Angeles (key 5) and Australia. Their passages (`$9F51`) with bits 7 and 3 set need to be understood first.

## The passages, understood (2026-12-28)
The entries of `$9F51` are entrances, see docs/ARROW.md. `links()` in `tools/routes/routes.py` follows every pipe through the map; for all straight pipes the end agrees with the other
entrance in the table. Entries with bits 7 and 3 (by itself, sideways) are chained: the end of one pipe is the entrance of the next (Egypt `748D` > `7983` > `D1C3` > `58C1` > `80C1`).
With the stricter rules of 2026-12-28 (pipes solid, no standing inside a platform) Kazakh, Egypt, Japan and the boss of China are reached. 
