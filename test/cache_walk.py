"""cache_walk.py <old rom> <new rom> [walks]: the tile look-up with its memory kept between calls, as in the game. Strider and three enemies
walk about in random maps; now and then a tile type is loaded, the map changes, or the stage changes, through the game's own routines or
the hooks at them. Every answer must be the original's."""
import sys
src = open("test/equal.py").read(); ns = {"__name__": "x"}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu, random = ns["Cpu"], ns["random"]
A, B = (open(p, "rb").read()[16:] for p in sys.argv[1:3]); old, new = Cpu(A, A), Cpu(B, A)
L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open("build/u/s.lbl")}
rnd = random.Random(7); N = int(sys.argv[3]) if len(sys.argv) > 3 else 20
OWN = set(range(0x583, 0x5B6)) | set(range(0x640, 0x650)) | set(range(0x4E5, 0x4F6)) | {0x518, 0, 1, 2}
bad = calls = co = cn = 0; ev = {}
def w16(r, a, v): r[a], r[a+1] = v & 255, v >> 8
MAPS = []                                             # the real maps: random ones would have tile numbers no stage has
for s_ in range(11):
    e_ = 0x3C000 + 0xD41 + 8*(s_ + 1); f_ = A; k_ = (f_[0x3C000 + 0xE19 + s_] + 8) & 15; q_ = [f_[e_ + i] | f_[e_ + i + 1] << 8 for i in (0, 2, 4)]
    MAPS.append([f_[k_*0x4000 + (p & 0x3FFF)] | f_[k_*0x4000 + (p & 0x3FFF) + 1] << 8 for p in q_])
def newmap(r):
    for a, v in zip((0xA7, 0xCC, 0xCE), MAPS[r[0xCB]]): w16(r, a, v)
for walk in range(N):
    r = bytearray(rnd.randbytes(0x800)); r[0xCB] = rnd.randrange(11); newmap(r)
    for k in range(0x600, 0x700): r[k] &= 31
    for a in (*range(0x5A5, 0x5B5), *range(0x640, 0x650), *range(0x4E5, 0x4F6)): r[a] = 0               # as after switching on
    new.run(L["forgetTiles"], r, 0, 0, 0, 0, 1); r = bytearray(new.ram)
    code = [rnd.choice((0xF9, 0xFB, 0x06)) for _ in range(4)]; code[0] = 0xF9          # the bank each object's code is in
    pos = [[rnd.randrange(0x800), rnd.randrange(0x960)] for _ in range(4)]
    for frame in range(60):
        e = rnd.random()
        if e < .03:                                      # one tile type, through the loader's own instruction
            r[0xC8] = rnd.randrange(64); r[0x01D0] = 0
            x = r[0xC8]; v = rnd.randrange(32); new.run(L["setTile"], r, v, x, 0, 0, 15); assert new.X == x; r = bytearray(new.ram); assert r[0x600 + x] == v; ev["tile"] = ev.get("tile", 0) + 1
        elif e < .06: r[0xCB] = rnd.randrange(11); newmap(r); new.run(L["forgetTiles"], r, 0, 0, 0, 0, 1); r = bytearray(new.ram); ev["map"] = ev.get("map", 0) + 1
        for p in pos:
            p[0] = (p[0] + rnd.randrange(-3, 4)) % 0x800; p[1] = (p[1] + rnd.randrange(-3, 4)) % 0x960
            if rnd.random() < .01: p[0], p[1] = rnd.randrange(0x800), rnd.randrange(0x960)
        for who, (wx, wy) in enumerate(pos):
            for dx, dy in ((0, 0), (0, -16), (7, 0), (-7, 0), (0, 0)):
                x, y = (wx + dx) % 0x900, (wy + dy) % 0xA50    # sometimes outside the level
                line, row = y % 240, y // 240
                if who == 0:
                    w16(r, 0xF1, 0x500); cam = rnd.randrange(256); r[0x508] = cam; w16(r, 0x53B, (x - cam) % 0x800)
                    cy = rnd.randrange(240); w16(r, 0x53E, 0); s = rnd.randrange(240); d = (y - s) % (240*8); r[0x50B] = s; r[0x53E], r[0x53F] = d % 240, d // 240
                    X = 0
                else:
                    X = who * 0x20; r[0xF1], r[0xF2] = X, 2; w16(r, 0x208 + X, x); r[0x20B + X], r[0x20C + X] = line, row
                    r[0x20D + X] = code[who]
                r[0x5E] = code[who]; bk = code[who] & 15; bk = {9: 1, 11: 3, 6: 14}[bk]
                pc = rnd.choice((0xDFB8, 0xDF1E)); a, c, yy = rnd.randrange(256), rnd.randrange(2), rnd.randrange(256)
                keep = r[0x552]; old.run(pc, r, a, X, yy, c, bk); new.run(pc, r, a, X, yy, c, bk); calls += 1; co += old.cyc; cn += new.cyc
                d = [k for k in range(0x800) if old.ram[k] != new.ram[k] and k not in OWN and not 0x1A0 <= k <= 0x1E0]
                f = [n for n in "AXYCZN" if getattr(old, n) != getattr(new, n)]
                if d or f or old.bank != new.bank:
                    bad += 1
                    if bad < 6: print("walk %d frame %d who %d at %d,%d:" % (walk, frame, who, x, y), ["%03X" % k for k in d], [(n, getattr(old, n), getattr(new, n)) for n in f], old.bank, new.bank)
                r = bytearray(new.ram)
print("%d look-ups, %d wrong, events %s, cycles %.0f -> %.0f (%+.0f%%)" % (calls, bad, ev, co/calls, cn/calls, 100*(cn-co)/co)); sys.exit(bad > 0)
