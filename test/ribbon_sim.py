"""ribbon_sim.py <rom> <labels>: runs the start of the title in a small 6502, rebuilds the ribbon from the picture memory and compares it with the drawing"""
import random, sys
argv = sys.argv; src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)
rb = {"__name__": "x"}; exec(open("tools/ribbon.py").read(), rb); want = rb["ribbon"](96, 16, "assets/ribbon_letters.txt", 11)
class Cpu(ns["Cpu"]):
    def rd(s, a): return s.w[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if 0x6000 <= a < 0x8000: s.w[a - 0x6000] = v
        elif a == 0x2006: s.adr = (s.adr << 8 | v) & 0xFFFF
        elif a == 0x2007: s.v[s.adr & 0x3FFF] = v; s.t.add(s.adr); s.adr += 1
        else: super().wr(a, v)
rom = open(argv[1], "rb").read()[16:]; L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(argv[2])}
c = Cpu(rom, rom); c.v = bytearray(b"\xA5" * 0x4000); c.w = bytearray(0x2000); c.adr = 0; c.t = set(); r = random.Random(1).randbytes(0x800); c.run(L["titleStart"], r, 0, 0, 0, 0, bank=5)
bad = 0
for y in range(16):
    for x in range(96):
        X, Y = 32 + x, 112 + y; t = c.v[0x2000 + (Y >> 3) * 32 + (X >> 3)]; p = (c.v[0x1000 + t * 16 + (Y & 7)] >> 7 - (X & 7) & 1) | (c.v[0x1008 + t * 16 + (Y & 7)] >> 7 - (X & 7) & 1) << 1
        pal = c.v[0x23C0 + (Y >> 5) * 8 + (X >> 5)] >> ((X >> 4 & 1) * 2 + (Y >> 4 & 1) * 4) & 3; bad += p != want[y][x] or pal != 3
ok = set(range(0x17C0, 0x18A0)) | set(range(0x1E30, 0x1ED0)) | set(range(0x21C4, 0x21D0)) | set(range(0x21E4, 0x21F0)) | {0x23D9, 0x23DA, 0x23DB}
keep = {0x4CE: 2, **{a: 0 for a in (0x4D4, 0x4CD, 0x4D0, 0x501, 0x4D1, 0x4D2)}}; ch = [hex(a) for a in range(0x800) if c.ram[a] != r[a] and a not in keep and a not in (0, 0x4FC) and not 0x1C0 <= a < 0x1E8]
print("wrong dots", bad, "| other places written", sorted(hex(a) for a in c.t ^ ok), "| memory", ch, [hex(a) for a, v in keep.items() if c.ram[a] != v], "| %d cycles" % c.cyc); sys.exit(bool(bad or c.t ^ ok or ch))
