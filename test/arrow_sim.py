"""arrow_sim.py <plus.nes> <labels>: the arrow's code in a small 6502, for every room, part of a room and goal, against the tables it was built from;
its sprites, its tiles and when it must not be there"""
import os, random, re, sys
QUICK = bool(os.environ.get("QUICK"))                       # QUICK=1: a sample of the rooms, a few seconds; the full run takes about 50 s and needs a ticket
argv = sys.argv; src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)
class Cpu(ns["Cpu"]):
    def rd(s, a): return s.w[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if 0x6000 <= a < 0x8000: s.w[a - 0x6000] = v
        elif a == 0x2000: s.nmi = v >> 7
        else: super().wr(a, v)
rom = open(argv[1], "rb").read()[16:]; L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(argv[2])}; R = random.Random(2); bad = 0
def fail(*a):
    global bad; bad += 1
    if bad < 12: print("WRONG", *a)
D = {}; k = None
for l in open("src/arrowdata.inc"):
    if l.startswith(".macro"): k = l.split()[1]; D[k] = []
    elif ".byte" in l: D[k] += [int(v[1:], 16) for v in l.split(".byte")[1].replace(" ", "").strip().split(",")]
    elif l.startswith("ARROW_") and "=" in l: D[l.split()[0]] = int(l.split("$")[1], 16)
t = open("tools/routes/arrows.py").read(); t = t[t.index("def unpack("):]; exec(t[:t.index("\ndef ")])       # the packed data, unpacked in Python: what the ROM's own unpacker must give
TABS, ART, PATS = unpack(bytes(sum((D["ARROW_PACK%d" % i] for i in range(5)), [])), D["ARROW_SETS"], (D["ARROW_END"] - D["ARROW_PATS"]) // 8)
RAW = bytes(sum(TABS, []) + ART + [p[i] << 4 | p[i + 1] for p in PATS for i in range(0, 16, 2)]); BASE = dict(zip(dict.fromkeys(D["ARROW_STAGES"]), [0]))
if ART != D["ARROW_ART"]: fail("the drawing in the packed data")
def title(w, limit=5000000):                                                # the title begins
    global c
    c = Cpu(rom, rom); c.w = bytearray(w); c.w[0x31] = 0; r = bytearray(0x800); r[0x45] = 0x90; c.run(L["arrowLoad"], bytes(r), 0, 0, 0, 0, bank=13, limit=limit); at = D["ARROW_TABS"] - 0x6000
    if c.w[0x3C] or c.w[0x3D] != 0xFF: fail("start values")
    if bytes(c.w[at:at + len(RAW)]) != RAW: fail("unpacked data, first at", next(hex(i) for i in range(len(RAW)) if c.w[at + i] != RAW[i]))
    if w is not full and c.w[0x1EE1]: fail("the arrow is off at the first start")
    if c.ram[0x45] != 0x90 or c.S != 0xE0: fail("interrupt or stack after unpacking", c.ram[0x45], c.S)
    return c.cyc
full = None; first = title(R.randbytes(0x2000)); full = bytes(c.w); title(b"\xFF" * 0x2000); again = title(full)
for k in range(12):                                          # one byte of the first 18 pages lost, or stopped in the middle: unpacked again
    w = bytearray(full); w[D["ARROW_TABS"] - 0x6000 + R.randrange(256 * D["ARROW_PAGES"])] ^= 1 << R.randrange(8)
    if k == 0: w = bytearray(full); w[L.get("arrowMark", 0x7EE0) - 0x6000] = 0
    try: title(w, 2 * again); fail("damaged data not noticed")
    except Exception as e:
        if "endless" not in str(e): raise
title(full)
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
# the story: what he holds, the country of the next goal, its table here. None of this comes from the tables of the ROM
NAMES = {0: ["file 1", "file 2", "file 3", "key 4", "boss", "ship"], 2: ["aqua", "key 2", "ship"], 9: ["file 4", "ship"], 3: ["magnet", "boss", "ship"], 4: ["boss", "Matic", "ship"], 7: ["exit", "ship"], 8: ["key 5"], 10: ["exit", "ship"]}
TABLE = {}; n = 0
for s, l in NAMES.items():
    for x in l: TABLE[s, x] = n; n += 1
first_ = {}; n = 0
for s, l in NAMES.items(): first_[s] = n; n += 1 + max(max(TABS[TABLE[s, x]]) for x in l)      # every stage has patterns of its own
STORY = [((0, 0, F()), {0: "file 1"}), ((0, 0, F(1)), {0: "file 2"}), ((0, 0, F(1, 2)), {2: "aqua", 1: 2}), ((0, 0x80, F(1, 2)), {2: "key 2", 1: 2}), ((F(2), 0x80, F(1, 2)), {0: "file 3"}), ((F(2), 0x80, F(1, 2, 3)), {9: "file 4"}),
    ((F(2), 0x80, F(1, 2, 3, 4)), {3: "magnet"}), ((F(2), 0xC0, F(1, 2, 3, 4)), {0: "key 4"}), ((F(2, 4), 0xC0, F(1, 2, 3, 4)), {3: "boss"}), ((F(2, 3, 4), 0xC0, F(1, 2, 3, 4)), {0: "boss"}), ((F(2, 3, 4), 0xC0, F(1, 2, 3, 4, 5)), {4: "boss"}),
    ((F(2, 3, 4), 0xC0, F(1, 2, 3, 4, 5, 6)), {7: "exit", 8: "key 5"}), ((F(2, 3, 4, 5), 0xC0, F(1, 2, 3, 4, 5, 6)), {10: "exit", 4: "Matic"}), ((F(2, 3, 4, 5) | 1, 0xE3, F(1, 2, 3, 4, 5, 6)), {})]
def one(s, held, ana, want, room, part):
    x = (room & 7) * 256 + (part & 3) * 64 + R.randrange(64); y = (room >> 3) * 240 + (part >> 2) * 60 + R.randrange(60)
    if y < 8: return
    if s == 6: v = 14
    elif s == 1: v = want if want is not None else 0 if room & 7 == 0 and x < 32 else 6
    else:
        k = TABLE[s, want or ("ship" if s != 8 else "key 5")]; v = PATS[first_[s] + TABS[k][room]][part]
    step(x, y, held, ana, next_=(v + 1) & 7, xCB=s)
    if c.w[0x3D] != 0xFF: fail("turns at once")
    q = step(x, y, held, ana, next_=v if v < 14 else 9, xCB=s, dir_=3)
    if c.w[0x3D] != (v if v < 14 else 0xFF if v == 14 else 3): fail("stage", s, "to", want, "room", room, "part", part, "is", c.w[0x3D], "not", v)
    if c.bank != 14 or c.S != 0xE0: fail("bank or stack", c.bank, c.S)
    d = [hex(i) for i in range(3, 0x7F0) if c.ram[i] != q[i] and not 0x1B8 <= i < 0x1E8]
    if d: fail("memory", d[:5])
    if s != 6: slow[1] = max(slow[1], c.cyc)
seen = set()
for held, goals in STORY:
    for s in (0, 1, 2, 3, 4, 6, 7, 8, 9, 10):
        w = goals.get(s); key = (s, w); every = s not in (1, 6) and key not in seen; seen.add(key)
        for room in (R.sample(range(64), 5) if every and QUICK else range(64) if every else R.sample(range(64), 3) if s != 1 else range(64, 72)):
            for part in (range(16) if every else R.sample(range(16), 3)): one(s, held, 0, w, room, part)
        if held[2] and s != 6:                               # a file waits for the Blue Dragon: to the ship from everywhere
            one(s, held, held[2] & -held[2], None, R.randrange(64) if s != 1 else 64, R.randrange(16))
if len({k for k in seen if k[0] in NAMES}) != len(TABS) + 1: fail("not every table tried", len(seen))      # (stage 8 has one table for both)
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
c.w = bytearray(base); q = step(700, 900, tick=1, dir_=2); on = c.ram[0x7F0]; base = bytes(base[:0x1EE1]) + b"\x01" + bytes(base[0x1EE2:]); q = step(700, 900, tick=1, dir_=2)       # switched off by the player
if on >= 0xF0 or c.ram[0x7F0] < 0xF0: fail("the switch")
base = bytes(base[:0x1EE1]) + b"\0" + bytes(base[0x1EE2:])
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
print(("SAMPLE ONLY: " if QUICK else "") + "%d ways (14 states of the story, 10 stages) x 64 rooms x 16 parts; cycles: a step with the arrow %d, every 8th step %d, loading a shape %d; title: first start %d, later %d" % (len(TABS), *slow, first, again)); print("PASS" if not bad else "FAIL %d" % bad); sys.exit(bool(bad))
