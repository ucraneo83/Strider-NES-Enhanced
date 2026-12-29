"""rows.py <reference rom> <new rom> [walks]: both ROMs through the same random camera movement, step by step. After every step all memory
(but the scratch bytes) and the whole screen memory must be the same. Prints the cycles of a step"""
import random, sys
A = sys.argv[:]; src = open("test/scroll_walk.py").read(); sys.argv = ["x", A[1]]; g = {}; exec(src[:src.index("def walk(")], g); sys.argv = ["x", A[2]]; h = {}; exec(src[:src.index("def walk(")], h)
P, Q = g["c"], h["c"]; tile, colour = g["tile"], g["colour"]
SCR = {0x5B6} | set(range(0x380, 0x400)) | set(range(0x00, 0x0B)) | set(range(0x104, 0x134)) | set(range(0x164, 0x194)) | {0xAF, 0xB0, 0xB1, 0x518} | set(range(0x1A0, 0x1E1)) - set(range(0x194, 0x1BC))
MAPS = []; R = g["rom"]
for s in range(11):
    e = 0x3C000 + 0xD41 + 8*(s+1); k = (R[0x3C000 + 0xE19 + s] + 8) & 15; q = [R[e+i] | R[e+i+1] << 8 for i in (0, 2, 4)]; MAPS.append((k, [R[k*0x4000 + (p & 0x3FFF)] | R[k*0x4000 + (p & 0x3FFF) + 1] << 8 for p in q]))
r = random.Random(int(A[4]) if len(A) > 4 else 5); bad = n = 0; cost = {}
for w in range(int(A[3]) if len(A) > 3 else 6):
    st = r.randrange(11); bank, ptr = MAPS[st]; ram = bytearray(0x800); w16 = lambda a, v: ram.__setitem__(slice(a, a+2), bytes((v & 255, v >> 8)))
    for a, v in zip((0xA7, 0xCC, 0xCE), ptr): w16(a, v)
    cx, cy = r.randrange(30, 180) * 8, r.randrange(40, 200) * 8
    ram[0xCB] = st; ram[0xA0] = 0x88; ram[0x45] = 0x90; ram[0x46] = 0x18; ram[0xA2], ram[0xA3], ram[0xA5], ram[0xA6] = cx & 255, cx >> 8, cy % 240, cy // 240; ram[0x53A:0x540] = ram[0xA1:0xA7]
    P.vram = bytearray(r.randbytes(0x800)); Q.vram = bytearray(P.vram); ram[0x680:0x700] = r.randbytes(0x80); ra, rb = bytearray(ram), bytearray(ram)
    left = 0
    for f in range(70):
        if left == 0: left = r.randrange(1, 9); ev = r.choice((1, 0x81, 2, 0x82, 2, 0x82))
        left -= 1; e = ev if r.random() < .8 else r.choice((1, 0x81, 2, 0x82, 0))
        for c, m in ((P, 0), (Q, 1)):
            x = rb if m else ra; x[0x517] = e; c.run(0xCE9C, x, 0, 0, 0, 0, bank=bank); x = bytearray(c.ram); t = c.cyc; x[0x517] = 0
            for a in (0x158, 0x1B8):
                if x[a] & 0x80: x[a] |= 0x40
            if m: rb = x
            else: ra = x
            cost.setdefault(e, [[], []])[m].append(t)
        d = [k for k in range(0x800) if ra[k] != rb[k] and k not in SCR and not (0x138 + ra[0x137] <= k < 0x158 or 0x198 + ra[0x197] <= k < 0x1B8)]   # behind the end of a list nothing is sent
        for c, m in ((P, 0), (Q, 1)):
            c.inc = 1; c.run(0xC96B, rb if m else ra, 0, 0, 0, 0, bank=bank)
            if m: rb = bytearray(c.ram)
            else: ra = bytearray(c.ram)
        v = [k for k in range(0x800) if P.vram[k] != Q.vram[k]]; n += 1
        if d or v:
            bad += 1
            if bad < 7: print("walk %d step %d event %02X stage %d A5 %d A6 %d:" % (w, f, e, st, ra[0xA5], ra[0xA6]), ["%03X:%02X/%02X" % (k, ra[k], rb[k]) for k in d[:10]], "screen", ["%03X:%02X/%02X" % (k, P.vram[k], Q.vram[k]) for k in v[:8]], len(v))
            rb = bytearray(ra); Q.vram = bytearray(P.vram)
print("%d steps, %d different" % (n, bad))
for e in sorted(cost): a, b = cost[e]; print("event %02X: average %5.0f -> %5.0f cycles, most %5d -> %5d" % (e, sum(a)/len(a), sum(b)/len(b), max(a), max(b)))
