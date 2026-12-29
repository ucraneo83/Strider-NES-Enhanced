"""mapsets.py <original.nes> <out.inc>: which 16 px tiles are walls or platforms, one bit each, for every tile set the map
page needs. Taken from the player's own ROM at build time; the result is not stored in the repository."""
import sys
A = open(sys.argv[1], "rb").read()[16:]
F = lambda a: A[0x3C000 + a - 0xC000]
R = lambda b, a: A[b * 0x4000 + (a & 0x3FFF)]
# place: stage and tile set (its record), then the second set some of its pages use
SETS = [("Kazakh", 0, 0x801A), ("Kazakh2", 0, 0x808A), ("China", 3, 0x801A), ("Africa", 4, 0x933A), ("Africa2", 4, 0x92CA), ("LosAngeles", 7, 0xA88A),
        ("LosAngeles2", 8, 0xA01A), ("Japan", 9, 0xA08A), ("Australia", 10, 0xA0FA), ("Egypt", 2, 0x9B5A), ("Egypt2", 1, 0x9BCA), ("RedDragon", 6, 0x801A)]
def types(stage, rec):
    b = F(0xCE19 + stage) + 8 & 15; base = R(4, 0x8004) | R(4, 0x8005) << 8; t = []
    for i in range(64):
        n = R(b, rec + 64 + i // 2) << 4 * (i % 2) & 0xFF
        t.append(R(4, base + (n >> 4 & 3) * 256 + R(b, rec + i)) + (16 if n & 0x80 else 0))
    return t
def wall(t):                                                    # half or more of its four cells: slope, wall (also for the magnet boots) or platform
    return sum((F(0xDE85 + (t * 2 & 0xFF) + j) >> s & 15) in (1, 2, 3, 9, 10, 11, 15) for j in (0, 1) for s in (0, 4)) >= 2
def bits(stage, rec):
    w = [wall(t) for t in types(stage, rec)]
    return [sum(w[i * 8 + k] << 7 - k for k in range(8)) for i in range(8)]
if __name__ == "__main__":
    with open(sys.argv[2], "w") as f:
        for n, s, r in SETS: f.write("set%s: .byte %s\n" % (n, ", ".join("$%02X" % b for b in bits(s, r))))
