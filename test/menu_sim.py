"""menu_sim.py <original.nes> <new.nes>: draws the pause screen of both ROMs in a small 6502 and compares them,
for all levels; then walks through the story and prints the goal shown at every step."""
import random, re, sys
sys.argv_saved = sys.argv; src = open("test/equal.py").read(); i = src.index("old, new = (Cpu"); 
ns = {}; exec(compile(src[:i], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
class Ppu(Cpu):
    def __init__(s, rom): super().__init__(rom, rom); s.vram = {}; s.adr = 0
    def wr(s, a, v):
        if a == 0x2006: s.adr = (s.adr << 8 | v) & 0xFFFF; return
        if a == 0x2007: s.vram[s.adr & 0x3FFF] = v; s.adr += 1; return
        super().wr(a, v)
    def screen(s, level, keys=0x80, held=0, done=0, seed=1):
        r = random.Random(seed); s.vram = {}; s.ram = bytearray(r.randbytes(0x800)); s.ram[0x48B] = level; s.ram[0x4A8] = 0; s.ram[0x48D] = 1 | getattr(s, "goalboots", 0)
        s.ram[0x48C], s.ram[0x48E], s.ram[0x48F] = keys, held, done; s.ram[0x5C] = 0x80; s.ram[6] = 0
        s.A = s.X = s.Y = s.C = s.N = s.Z = s.V = 0; s.bank = 1; s.sh = []; s.sw = 0; s.S = 0xE0; s.cyc = 0; s.pc = 0xA6E0
        while s.pc != 0xA734:      # after the skills the game writes into the same box
            s.step()
            if s.cyc > 200000: raise Exception("endless at %04X" % s.pc)
        assert s.S == 0xE0, "stack"
        return dict(s.vram)
o, n = (Ppu(open(p, "rb").read()[16:]) for p in sys.argv[1:3])
def ch(t): t &= 0x7F; return "#" if t == 0x7F else chr(t) if 0x20 <= t < 0x60 else str(t) if t < 10 else "~"
def rows(v, a, b): return ["".join(ch(v.get(0x2000 + y*32 + x, 0xA0)) for x in range(32)) for y in range(a, b)]
bad = 0
for lv in range(10):
    a, b = o.screen(lv), n.screen(lv)
    d = [k for k in set(a) | set(b) if a.get(k) != b.get(k)]
    out = [k for k in d if not (12 <= (k-0x2000)//32 <= 16 and 2 <= k % 32 <= 16)]
    print("level %d: %d cells differ outside the goal box; cycles %d -> %d" % (lv+1, len(out), o.cyc, n.cyc)); bad += len(out)
    if out: print("   ", ["%04X:%02X/%02X" % (k, a.get(k, 0), b.get(k, 0)) for k in sorted(out)[:12]])
print("\n".join(rows(n.screen(3), 0, 29)))
def goal(keys, held, done): r = rows(n.screen(4, keys, held, done), 12, 17); return " / ".join(x[2:17].strip() for x in r if x[2:17].strip())
F = lambda *k: sum(0x80 >> (i-1) for i in k)
def goal(keys, boots, held, done):
    n.goalboots = boots; r = random.Random(1); r = rows(n.screen(4, keys, held, done), 12, 14); return " / ".join(x[2:17].strip() for x in r if x[2:17].strip())
K, B, H, D = F(1), 0, 0, 0
story = [("new game", "", 0), ("file 1", "H", 1), ("file 2", "H", 2), ("aqua boots", "B", 1), ("key 2", "K", 2), ("file 3", "H", 3), ("file 4", "H", 4), ("magnet boots", "B", 2), ("key 4", "K", 4), ("key 3", "K", 3),
 ("file 5", "H", 5), ("file 6", "H", 6), ("key 5", "K", 5), ("Matic", "K", 8)]
want = ["TO KAZAKH / FILE 1", "TO KAZAKH / FILE 2", "TO EGYPT / AQUA BOOTS", "TO EGYPT / KEY 2", "TO KAZAKH / FILE 3", "TO JAPAN / FILE 4", "TO CHINA / MAGNET BOOTS", "TO KAZAKH / KEY 4", "TO CHINA / KEY 3", "TO KAZAKH / FILE 5",
 "TO AFRICA / FILE 6", "TO LOS ANGELES / KEY 5", "TO AUSTRALIA / MATIC", "TO RED DRAGON"]
for (t, v, k), w in zip(story, want):
    if v == "H":
        H |= F(k); x = goal(K, B, H, D); bad += x != "BLUE DRAGON / ANALYZE FILE %d" % k; print("%-14s %s" % (t, x)); D |= F(k)
    if v == "B": B |= F(k)
    if v == "K": K |= F(k)
    x = goal(K, B, H, D); bad += x != w; print("%-14s %s%s" % (t, x, "" if x == w else "   WRONG, expected " + w))
# the cursor: remembered, but only if the trick is known at this level
lbl = {l.split()[2][1:]: int(l.split()[1], 16) for l in open("build/u/s.lbl")}
know = [1, 1, 2, 3, 5, 6, 7, 8, 9, 10]
for lv in range(10):
    for t in list(range(10)) + [0xFF]:
        r = bytearray(random.Random(t).randbytes(0x800)); r[0x48B] = lv; r[0x567] = t
        n.vram = {}; n.run(lbl["lastTrickCursor"], r, 0, 0, 0, 0)
        want = t if t < know[lv] else 0
        if n.ram[0x4B7] != want or n.X != 0: print("cursor: level", lv, "trick", t, "->", n.ram[0x4B7]); bad += 1
print("cursor memory:", "ok" if not bad else "WRONG")
sys.exit(bool(bad))
