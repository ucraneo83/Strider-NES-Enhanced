"""widths.py <rom>: sprites per screen line of Strider's poses, drawn with the game's own code ($E8D1 picks the picture, $EEE4 draws)"""
import sys
src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
rom = open(sys.argv[1], "rb").read()[16:]; c = Cpu(rom, rom)
def pose(n, x=120, y=160):
    r = bytearray(0x800); r[0xF1], r[0xF2] = 0, 5; r[0xF5] = 7; r[0x508], r[0x50B] = x, y
    c.run(0xE8D1, r, n, 0, 0, 0, bank=1); r = bytearray(c.ram); r[0xFD] = 0; r[0xF4] = 0; r[0xF1], r[0xF2] = 0, 5; r[0xF5] = 7
    c.run(0xEEE4, r, 0, 0, 0, 0, bank=1); k = c.ram[0xF4] // 4
    return [(c.ram[0x700+4*i], c.ram[0x701+4*i], c.ram[0x702+4*i], c.ram[0x703+4*i]) for i in range(k)]
def lines(sp):
    n = {}
    for y, t, a, x in sp:
        if y < 0xEF:
            for l in range(y, y+8): n[l] = n.get(l, 0) + 1
    return n
names = {0x00: "standing, left", 0x48: "standing, right", 0x0F: "swing, standing right", 0x0A: "swing, standing left", 0x4F: "swing, ducking right", 0x4A: "swing, ducking left", 0x59: "swing, in the air right", 0x63: "swing, walking right", 0x19: "jump", 0x02: "walk"}
for b, nm in names.items():
    for f in range(5 if "swing" in nm else 1):
        try: s = pose(b + f)
        except Exception as e: print("%-26s %d: %s" % (nm, f, e)); continue
        l = lines(s); print("%-26s step %d: %2d sprites, at most %d on a line, %d lines above 5 | x %s..%s" % (nm, f, len(s), max(l.values() or [0]), sum(v > 5 for v in l.values()), min([q[3] for q in s] or [0]) - 120, max([q[3] for q in s] or [0]) - 112))
