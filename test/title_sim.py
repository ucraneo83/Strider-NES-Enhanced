"""title_sim.py <rom> <labels>: runs the start of the title in a small 6502; it must set what the original sets and draw nothing"""
import random, sys
argv = sys.argv; src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)

class Cpu(ns["Cpu"]):
    def rd(s, a): return s.w[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if 0x6000 <= a < 0x8000: s.w[a - 0x6000] = v
        elif a == 0x2006: s.adr = (s.adr << 8 | v) & 0xFFFF
        elif a == 0x2007: s.v[s.adr & 0x3FFF] = v; s.t.add(s.adr); s.adr += 1
        else: super().wr(a, v)
rom = open(argv[1], "rb").read()[16:]; L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(argv[2])}
c = Cpu(rom, rom); c.v = bytearray(b"\xA5" * 0x4000); c.w = bytearray(0x2000); c.adr = 0; c.t = set(); r = random.Random(1).randbytes(0x800); c.run(L["titleStart"], r, 0, 0, 0, 0, bank=5)
keep = {0x4CE: 2, **{a: 0 for a in (0x4D4, 0x4CD, 0x4D0, 0x501, 0x4D1, 0x4D2)}}; ch = [hex(a) for a in range(0x800) if c.ram[a] != r[a] and a not in keep and a not in (0, 0x4FC) and not 0x1C0 <= a < 0x1E8]
print("places of the picture written", len(c.t), "| memory", ch, [hex(a) for a, v in keep.items() if c.ram[a] != v], "| %d cycles" % c.cyc); sys.exit(bool(c.t or ch))
