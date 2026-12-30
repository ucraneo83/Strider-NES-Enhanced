"""map_sim.py <original.nes> <plus.nes> <labels> [picture.png]: the map page in a small 6502. Notes rooms while Strider walks, draws the page
and compares every pixel with a drawing made straight from the original's data."""
import random, sys
argv = sys.argv; src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)
sys.path.insert(0, "tools"); import mapsets as M; sys.path.pop(0)          # tools/dis.py would hide the module of that name
orig, rom = (open(p, "rb").read()[16:] for p in argv[1:3]); L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(argv[3])}
R = random.Random(3); bad = 0
def fail(*a):
    global bad; bad += 1
    if bad < 12: print("WRONG", *a)
class Cpu(ns["Cpu"]):
    def rd(s, a): return s.w[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if a == 0x2000: return                               # the interrupt is off while the arrow is unpacked
        if 0x6000 <= a < 0x8000: s.w[a - 0x6000] = v
        elif a == 0x2006: s.adr = (s.adr << 8 | v) & 0xFFFF
        elif a == 0x2007: s.v[s.adr & 0x3FFF] = v; s.adr += 1
        else: super().wr(a, v)
c = Cpu(rom, rom); c.v = bytearray(0x4000); c.adr = 0
PLACES = [("KAZAKH", 0, 8), ("CHINA", 3, 8), ("AFRICA", 4, 8), ("LOS ANGELES", 7, 8), ("LOS ANGELES", 8, 8), ("JAPAN", 9, 8), ("AUSTRALIA", 10, 8), ("EGYPT", 2, 9), ("RED DRAGON", 6, 8)]
def second(n, col, row): return n == 0 and (row < 3 or row < 6 and col >= 6) or n == 2 and row < 3 and col < 6 or n == 7 and row == 8
def ptrs(st):
    b = M.F(0xCE19 + st) + 8 & 15; e = 0xCD41 + 8 * (st + 1); return b, [M.R(b, p) | M.R(b, p + 1) << 8 for p in (M.F(e + i) | M.F(e + i + 1) << 8 for i in (0, 2, 4))]
SET = {0: (0x801A, 0x808A), 1: (0x801A, 0), 2: (0x933A, 0x92CA), 3: (0xA88A, 0), 4: (0xA01A, 0), 5: (0xA08A, 0), 6: (0xA0FA, 0), 7: (0x9B5A, 0x9BCA), 8: (0x801A, 0)}
def want(n, col, row):                                       # 16 lines of 16 pixels
    st = PLACES[n][1]; b, (mp, blk, scr) = ptrs(st); k = second(n, col, row); s2 = 1 if n == 7 and k else st
    w = [M.wall(t) for t in M.types(s2, SET[n][k])]; sc = scr + M.R(b, mp + row * 8 + col) * 64; g = []
    for y in range(15): g.append([w[M.R(b, blk + M.R(b, sc + (y >> 1) * 8 + (x >> 1)) * 5 + (y & 1) * 2 + (x & 1))] for x in range(16)])
    return g + [g[14]]
press = []                                                   # buttons for the open map, one per picture
def run(pc, ram, bank, stop=None, stub=()):
    r = c.ram = bytearray(ram); c.A = c.X = c.Y = c.C = c.N = c.Z = c.V = 0; c.bank = bank; c.sh = []; c.sw = 0; c.S = 0xE0; c.cyc = 0; c.pc = pc; c.push(0xFF); c.push(0xFE); steps = []; t0 = 0
    while c.pc not in (0xFFFF, stop):
        if c.pc in stub:
            if c.pc == 0xC023:
                steps.append(c.cyc - t0); t0 = c.cyc
                if c.ram[0x46] == 0x1E and len(steps) > 200: return steps
                if c.ram[0x46] == 0x1E: c.ram[0x54] = press.pop() if press else 0x10 if len(steps) > 150 else 0; steps += [0] * 40
                for z in list(range(16)): c.ram[z] = R.getrandbits(8)            # sound and controllers use them in between
                if c.bank != 1: fail("the time is given back in bank", c.bank)
                c.bank = 1
            elif c.pc == 0xB465: c.ram[0x46] = 0
            elif c.pc == 0xC04E: c.bank = c.A + 8 & 15
            c.pc = (c.pull() | c.pull() << 8) + 1; continue
        c.step()
        if c.cyc > 6e6: raise Exception("endless at %04X" % c.pc)
    return steps
pics = []; longest = 0
for n, (name, st, rows) in enumerate(PLACES):
    for slot in ((0, 1, 2) if n in (0, 7) else (n % 3,)):
        b, (mp, blk, scr) = ptrs(st); c.w = bytearray(R.randbytes(0x2000)); c.w[0x31] = slot
        run(L["clearVisits"], bytes(0x800), 5); before = bytes(c.w); been = set()
        r = bytearray(R.randbytes(0x800))
        for a, v in ((0xA7, mp), (0xCC, blk), (0xCE, scr)): r[a], r[a + 1] = v & 255, v >> 8
        for i in range(60):                                  # places in the stage; Strider's feet at (x, y)
            x, y = R.randrange(2048), R.randrange(9, rows * 240) if i else 8 * 240 + 100 if rows == 9 else 77
            cx = max(0, x - R.randrange(20, 236)); sx = x - cx; sy = R.randrange(40, 230); cy = y - sy
            if cy < 0: cy, sy = 0, min(y, 239); y = sy
            if sy < 9: continue
            r[0xCB] = 1 if n == 7 and y >= 1920 else st; r[0x46], r[0x4A0], r[0xFF], r[0x524] = 0x1E, 0, 0, 0
            r[0x508], r[0x53B], r[0x53C] = sx, cx & 255, cx >> 8; r[0x50B], r[0x53E], r[0x53F] = sy, cy % 240, cy // 240
            run(L["visit"], r, 5); by = y - 8; h = (x >> 8, by // 240); been.add(h)
            d = [k for k in range(0x800) if c.ram[k] != r[k] and not 0x1C0 <= k < 0x1E8]
            if d: fail("visit changes", ["%03X" % k for k in d][:5])
            if (c.w[0x38], c.w[0x37], c.w[0x39], c.w[0x3A]) != (*h, x & 255, by % 240): fail("position", x, y, h, c.w[0x36:0x3B].hex())
        for z, v in ((0x4A0, 2), (0x4A0, 0xC4), (0xFF, 5), (0x524, 0x80), (0x46, 0), (0xCB, 5), (0xCB, 12)):   # no notes in scenes, speech, doors
            q = bytearray(r); q[z] = v; q[0x508] ^= 0x80; w1 = bytes(c.w); run(L["visit"], q, 5)
            if c.w != w1: fail("noted during", hex(z), v)
        off = [k for k in range(0x30, 0x2000) if c.w[k] != before[k] and not (0x36 <= k <= 0x3B or 0x80 + 80 * slot + n * 8 + n // 8 <= k < 0x80 + 80 * slot + n * 8 + n // 8 + rows)]
        if off: fail("wrong memory", [hex(k) for k in off][:5])
        rec = bytes(c.w); r[0x5E] = 1 - 8 & 255; r[0xCB] = st
        r[0x54] = 0; r[0x51] = 0; run(L["inMenu"], r, 5); t = c.w[(c.ram[0x4F] | c.ram[0x50] << 8) - 0x6000:][:c.ram[0x51]]
        if c.X or t != b"START: MAP" or (c.ram[0x4E], c.ram[0x4D]) != (0x23, 0x84): fail("hint", c.X, t)
        r[0x54] = 0x10; run(L["inMenu"], r, 5)
        if c.X != 1 or c.ram[0x51]: fail("Start in the menu", c.X)
        c.v = bytearray(b"\xA0" * 0x4000); c.v[0x1000:0x2000] = R.randbytes(0x1000); c.v[0x1A00:0x1A10] = bytes(16)
        steps = run(L["mapMain"], c.ram, 1, 0xA6D2, (0xC037, 0xB465, 0xC03D, 0xC046, 0xC023, 0xC040, 0xC04E)); m = [s for s in steps if s > 1000]; longest = max(longest, max(m))
        if c.pc != 0xA6D2 or c.S != 0xDE: fail("the way back", hex(c.pc), c.S)
        if c.bank != 1: fail("bank at the end", c.bank)
        txt = "".join(chr(t & 0x7F) for t in c.v[0x2060:0x2080]).strip(); 
        if txt != name: fail("name", txt)
        here = (c.w[0x38], c.w[0x37]); miss = 0; pic = []
        for y in range(48, 48 + 144):
            line = []
            for x in range(64, 192):
                t = c.v[0x2000 + (y >> 3) * 32 + (x >> 3)]; at = c.v[0x23C0 + (y >> 5) * 8 + (x >> 5)] >> ((x >> 4 & 1) * 2 + (y >> 4 & 1) * 4) & 3
                px = (c.v[0x1000 + t * 16 + (y & 7)] >> 7 - (x & 7) & 1) | (c.v[0x1008 + t * 16 + (y & 7)] >> 7 - (x & 7) & 1) << 1; line.append(c.v[0x3F00 + at * 4 + px] if px else 0x0F)
            pic.append(line)
        for row in range(9):
            for col in range(8):
                g = want(n, col, row) if (col, row) in been else [[0] * 16] * 16; w_ = 0x30 if (col, row) == here else 0x21
                for y in range(16):
                    for x in range(16): miss += pic[row * 16 + y][col * 16 + x] != (w_ if g[y][x] else 0x0F)
        ax, ay = c.ram[0x7FB] + 3, 0
        if ax != 64 + here[0] * 16 + (c.w[0x39] >> 4): fail("arrow", ax)
        if miss: fail(name, "%d pixels differ" % miss)
        print("%-12s slot %d: %2d rooms, %d pixels wrong, %d pictures to open" % (name, slot + 1, len(been), miss, len(m))); pics.append((name, pic))
print("longest step %d cycles (a picture has 29,780)" % longest)
# the switch of the arrow: up or down in the map, and what the page says
for was in (0, 1):
    for key in (0, 8, 4, 1, 2, 0x18):
        c.w[0x1EE1] = was; q = bytearray(c.ram); q[0x54] = 0x80 | key; q[0x51] = 0; r = bytearray(q); r[0x54] = 0x10; run(L["inMenu"], r, 5); press[:] = [key]
        run(L["mapMain"], c.ram, 1, 0xA6D2, (0xC037, 0xB465, 0xC03D, 0xC046, 0xC023, 0xC040, 0xC04E)); now = was ^ (key in (8, 4, 0x18)); t = bytes(b & 0x7F for b in c.w[(c.ram[0x4F] | c.ram[0x50] << 8) - 0x6000:][:c.ram[0x51]])
        if c.w[0x1EE1] != now or t != (b"ARROW OFF " if now else b"ARROW ON  ") or (c.ram[0x4E], c.ram[0x4D]) != (0x23, 0x4B): fail("switch", was, key, c.w[0x1EE1], t)
        if any(not b & 0x80 for b in c.w[(c.ram[0x4F] | c.ram[0x50] << 8) - 0x6000:][:c.ram[0x51]]): fail("letters that the map replaces")
        if [c.v[0x23C0 + 48 + i] for i in range(8)] != [0xAA] * 8: fail("colour of the switch")
# slots: a new game forgets the rooms, a game goes on with them, an older save without a map is cleared
for k in range(3):
    w = bytearray(R.randbytes(0x2000)); w[:0x30] = bytes(0x30); w[0x31] = k; c.w = w; r = bytearray(0x800); r[0x5C] = 0; r[0x5E] = 6
    def begin():
        c.ram = bytearray(r); c.run(L["callSave"], c.ram, 0, (L["begin"] - 1) & 255, 0, 0, bank=14); return bytes(c.w[0x80 + 80 * k:0x80 + 80 * k + 80])
    a = begin()
    if any(a[:79]) or a[79] != 0x4D: fail("new game keeps rooms")
    others = bytes(c.w[0x80:0x170]); r2 = bytearray(0x800); r2[0x48B:0x490] = b"\x03\x80\0\0\0"; r2[0x4FC] = 1; r2[0x4FD] = 0; r2[0x5E] = 6; keep = bytes(c.w); c.run(L["arrowLoad"], bytes(0x800), 0, 0, 0, 0, bank=13, limit=5000000); a13 = bytes(c.w[0x800:0xB00]); c.w = bytearray(keep); c.w[0x800:0xB00] = a13; c.run(L["checkSave"], r2, 0, 0, 0, 0, bank=14)
    c.w[0x80 + 80 * k + 5] = 0x5A
    if begin()[5] != 0x5A: fail("a game that goes on loses its rooms")
    c.w[0x80 + 80 * k + 79] = 0
    if any(begin()[:79]): fail("rooms without a mark kept")
    c.w[0x80 + 80 * k + 5] = 0x5A; r2[0x4FC] = 0x80; c.run(L["checkSave"], r2, 0, 0, 0, 0, bank=14)
    if c.w[0x80 + 80 * k + 5]: fail("a password's game keeps the old rooms")
print("PASS" if not bad else "FAIL %d" % bad)
if len(argv) > 4:
    from PIL import Image
    P = {0x0F: (0, 0, 0), 0x21: (76, 154, 236), 0x30: (252, 252, 252)}; s = Image.new("RGB", (4 * 136, ((len(pics) + 3) // 4) * 152), (80, 80, 80))
    for i, (_, p) in enumerate(pics):
        for y, l in enumerate(p):
            for x, v in enumerate(l): s.putpixel(((i % 4) * 136 + x, (i // 4) * 152 + y), P[v])
    s.resize((s.width * 2, s.height * 2), 0).save(argv[4])
sys.exit(bool(bad))
