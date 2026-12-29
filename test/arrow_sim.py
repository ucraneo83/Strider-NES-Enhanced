"""arrow_sim.py <plus.nes> <labels>: the arrow's code in a small 6502, for every room, part of a room and goal, against the tables it was built from;
its sprites, its tiles and when it must not be there"""
import random, re, sys
argv = sys.argv; src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)
class Cpu(ns["Cpu"]):
    def rd(s, a): return s.w[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if 0x6000 <= a < 0x8000: s.w[a - 0x6000] = v
        else: super().wr(a, v)
rom = open(argv[1], "rb").read()[16:]; L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(argv[2])}; R = random.Random(2); bad = 0
def fail(*a):
    global bad; bad += 1
    if bad < 12: print("WRONG", *a)
D = {}; k = None
for l in open("src/arrowdata.inc"):
    if l.startswith(".macro"): k = l.split()[1]; D[k] = []
    elif ".byte" in l: D[k] += [int(v[1:], 16) for v in l.split(".byte")[1].replace(" ", "").strip().split(",")]
D["ARROW_TABLES"] += D["ARROW_SHIP"]
c = Cpu(rom, rom); c.w = bytearray(R.randbytes(0x2000)); c.w[0x31] = 0; c.run(L["arrowLoad"], bytes(0x800), 0, 0, 0, 0, bank=13)
if c.w[0x3C] or c.w[0x3D] != 0xFF: fail("start values")
SH = [1, 3, 2, 3, 1, 3, 2, 3]; base = bytes(c.w); slow = [0, 0, 0]
def step(x, y, held=(0, 0, 0), ana=0, tick=8, tiles=None, dir_=0xFF, shown=0xFF, next_=0xFF, **m):   # Strider's body at x, y in the stage
    r = bytearray(R.randbytes(0x800)); cx = max(0, x - 120); cy = max(0, y - 100); sy = y - cy + 8
    for a, v in ((0xCB, 0), (0x46, 0x1E), (0x4A0, 0), (0xFF, 0), (0x524, 0), (0x5E, 6), (0x1F, tick), (0x508, x - cx), (0x53B, cx & 255), (0x53C, cx >> 8), (0x50B, sy), (0x53E, cy % 240), (0x53F, cy // 240), (0x4FC, 1), (0xA0, 0x80), (0x51, 0), (0xDE, 0), (0xDF, 0), (0x57, 0), (0x4B, 7), (0x4C, 7), (0x134, 0), (0x158, 0), (0x194, 0), (0x1B8, 0), (0xEA, 0x80), (0xEB, 0x45)): r[a] = v
    r[0x48B] = 3; r[0x48C] = 0x80 | held[0]; r[0x48D] = held[1]; r[0x48E] = held[2]; r[0x48F] = held[2] & ~ana
    for a, v in m.items(): r[int(a[1:], 16)] = v
    for i in range(0, 256, 4): r[0x700 + i] = 0xF8 if i > 100 else 50
    if "_full" in m: pass
    c.w = bytearray(base); c.w[0x3C] = (SH[dir_] if dir_ < 8 else 0) if tiles is None else tiles; c.w[0x3D] = dir_; c.w[0x3E] = shown; c.w[0x3F] = next_; q = bytes(r); c.run(L["arrowStep"], r, 0, 0, 0, 0, bank=14); return q
F = lambda *k: sum(0x80 >> i - 1 for i in k)
STORY = [((0, 0, 0), 0), ((0, 0, F(1)), 1), ((F(2), 0x80, F(1, 2)), 2), ((F(2), 0xC0, F(1, 2, 3, 4)), 3), ((F(2, 3, 4), 0xC0, F(1, 2, 3, 4)), 4)]
STORY = [(h, 0, g) for h, g in STORY] + [(h, 0, 5) for h in ((0, 0, F(1, 2)), (F(2), 0x80, F(1, 2, 3)), (F(2), 0x80, F(1, 2, 3, 4)), (F(2, 4), 0xC0, F(1, 2, 3, 4)), (0xFF, 0xE3, 0xFC))] + [((0, 0, F(1)), F(1), 5)]   # 5: back to the ship
for held, ana, goal in STORY:
    for room in range(64):
        for part in range(16):
            x = (room & 7) * 256 + (part & 3) * 64 + R.randrange(64); y = (room >> 3) * 240 + (part >> 2) * 60 + R.randrange(60)
            if y < 8 and room < 8: continue
            p = D["ARROW_TABLES"][goal * 64 + room]; v = D["ARROW_PATTERNS"][p * 8 + part // 2]; v = v & 15 if part & 1 else v >> 4
            step(x, y, held, ana, next_=(v + 1) & 7)
            if c.w[0x3D] != 0xFF: fail("turns at once")
            q = step(x, y, held, ana, next_=0xFF if v == 14 else v if v != 15 else 9)
            if c.w[0x3D] != (0xFF if v > 13 else v): fail("goal", goal, "room", room, "part", part, "is", c.w[0x3D], "not", v)
            if c.bank != 14 or c.S != 0xE0: fail("bank or stack", c.bank, c.S)
            d = [hex(i) for i in range(3, 0x800) if c.ram[i] != q[i] and not 0x1B8 <= i < 0x1E8]
            if d: fail("memory", d[:5])
            slow[1] = max(slow[1], c.cyc)
P = [[None] * 16 for _ in range(8)]
for d in range(8):
    q = step(700, 900, tick=1, dir_=d); o = c.ram[0x7F0:0x800]; pic = [[0] * 16 for _ in range(16)]; slow[0] = max(slow[0], c.cyc)
    for i in range(4):
        Y, t, a, X = o[i*4:i*4+4]
        if a & 0x3F != 1: fail("palette", a)
        for y in range(8):
            for x in range(8):
                yy = 7 - y if a & 0x80 else y; xx = x if a & 0x40 else 7 - x; b = D["ARROW_ART"][(SH[d] - 1) * 64 + (t - 0x58) * 16:]; pic[Y - 23 + y][X - 40 + x] = (b[yy] >> xx & 1) | (b[8 + yy] >> xx & 1) << 1
    P[d] = pic
    if any(c.ram[i] != q[i] for i in range(0x700, 0x7F0)): fail("other sprites touched")
rot = lambda p: [[p[15 - x][y] for x in range(16)] for y in range(16)]
if not (P[2] == rot(P[0]) and P[4] == rot(P[2]) and P[6] == rot(P[4]) and P[3] == [r for r in P[1][::-1]] and P[7] == [r[::-1] for r in P[1]] and P[5] == [r[::-1] for r in P[1][::-1]]): fail("a direction is drawn wrong")
for n, m in (("speech", dict(xFF=5)), ("change of rooms", dict(x524=0x80)), ("picture off", dict(x46=0x10)), ("menu", dict(x4A0=0xC0))):
    q = step(700, 900, tick=1, dir_=2, **m)
    if c.ram[0x7F0:0x800] != q[0x7F0:0x800]: fail("arrow during", n)
    if c.ram[0xA0] != q[0xA0] or c.ram[0xEA:0xEC] != q[0xEA:0xEC] or c.ram[0x5C0:0x600] != q[0x5C0:0x600]: fail("loads tiles during", n)
    if n in ("picture off", "menu") and c.w[0x3C]: fail("tiles not loaded again after", n)
for d in range(8):
    for had in range(4):
        q = step(700, 900, tick=1, tiles=had, dir_=d); drawn = c.ram[0x7F0] < 0xF0
        if had == SH[d]:
            if not drawn: fail("no arrow", d)
            continue
        slow[2] = max(slow[2], c.cyc); a = c.ram[0xEA] | c.ram[0xEB] << 8
        if drawn or a != 0x4580 or not c.ram[0xA0] & 0x10 or c.w[0x3C] != SH[d] or bytes(c.ram[0x5C0:0x600]) != bytes(D["ARROW_ART"][(SH[d] - 1) * 64:SH[d] * 64]): fail("loading", d, had, hex(a))
q = step(700, 900, tick=1, tiles=0, dir_=2, xA0=0x90)
if c.w[0x3C] or c.ram[0x5C0:0x600] != q[0x5C0:0x600] or c.ram[0x7F0] < 0xF0: fail("disturbs the game's own loading")
for a in range(0, 0x1000, 16):                               # a load of the game over the arrow: loaded again; elsewhere: not
    q = step(700, 900, tick=1, dir_=2, shown=2, xEA=a & 255, xEB=a >> 8); over = 0x540 < a < 0x5C0
    if (c.ram[0x7F0] >= 0xF0 and c.ram[0xEB] == 0x45) != over: fail("load of the game to", hex(a))
step(700, 900, tick=1, dir_=2, shown=2, xEA=0x80, xEB=5, xA0=0x90)
if c.ram[0x7F0] < 0xF0 or c.w[0x3C]: fail("shows the tiles of the game")
for n, m in (("a moving background", dict(x51=0xFF)), ("a column", dict(xDE=1)), ("a row", dict(xDF=1)), ("a buffer", dict(x134=0x80)), ("colours", dict(x57=0x86)), ("a late step", dict(x4B=8))):
    q = step(700, 900, tick=1, tiles=1, dir_=2, shown=4, **m)
    if c.w[0x3C] != 1 or c.ram[0xA0] != q[0xA0] or c.ram[0x5C0:0x600] != q[0x5C0:0x600] or c.ram[0x7F0] >= 0xF0: fail("loads a shape in spite of", n)
step(700, 900, tick=1, tiles=1, dir_=2, shown=4, xA0=0x90)
if c.ram[0x7F0] >= 0xF0 or c.ram[0x7F2] != 0x81 or c.w[0x3C] != 1: fail("the old arrow does not stay while the game loads")
print("6 goals (11 states of the story) x 64 rooms x 16 parts; cycles: a step with the arrow %d, every 8th step %d, loading a shape %d" % tuple(slow)); print("PASS" if not bad else "FAIL %d" % bad); sys.exit(bool(bad))
