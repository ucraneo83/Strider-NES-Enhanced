"""flicker.py <rom> [labels]: one swing beside an enemy, drawn with the game's own code; then the rule of the NES: on every line only
the first 8 sprites of the list are shown. Prints how much of Strider, blade and enemy is visible in each step."""
import sys
src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
rom = open(sys.argv[1], "rb").read()[16:]; c = Cpu(rom, rom)
draw = 0x8A0C
if len(sys.argv) > 2: draw = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(sys.argv[2])}.get("playerSprites", 0x8A0C)
BLADE = {0x38, 0x39, 0x3A, 0x3F}
def enemy_pic():                                            # an enemy picture of ordinary size: 3-4 wide, 10-16 sprites
    for n in range(0x100):
        r = bytearray(0x800); r[0xF1], r[0xF2] = 0, 2; r[0xF5] = 7; r[0x227], r[0x228] = 150, 160; r[0x208], r[0x20B] = 150, 160
        try: c.run(0xE871, r, n, 0, 0, 0, bank=6); r = bytearray(c.ram); r[0xFD] = r[0xF4] = 0; r[0xF1], r[0xF2] = 0, 2; r[0xF5] = 7; c.run(0xEEE4, r, 0, 0, 0, 0, bank=6)
        except Exception: continue
        k = c.ram[0xF4] // 4; sp = [(c.ram[0x700+4*i], c.ram[0x703+4*i]) for i in range(k)]
        if 11 <= k <= 16 and max(y for y, x in sp) <= 160 and min(y for y, x in sp) >= 112 and max(x for y, x in sp) - min(x for y, x in sp) in range(16, 28): return n, k
pic, npic = enemy_pic()
def frame(step, duck, count, dist, ram):
    r = bytearray(ram); r[0x4C] = r[0x4B] = count; r[0x542] = step; r[0x51B] = 1; r[0x508], r[0x50B] = 100, 160; r[0x54B] = 0x2E; r[0x46] = 0x18
    r[0x54C] = 3; r[0x50E] = 4 if duck else 0; r[0x55A] = r[0x55E] = 0; r[0xFD] = 0; r[0xF4] = 0; r[0xF5] = 7; r[0x510], r[0x511] = 1, 1; r[0xCB] = 0
    r[0xF1], r[0xF2] = 0, 5
    c.run(draw, r, 0, 0, 0, 0, bank=1); r = bytearray(c.ram); p_end = r[0xF4]
    r[0xF1], r[0xF2] = 0, 2; r[0x208], r[0x209], r[0x20B], r[0x20C] = 100 + dist, 0, 160, 0
    c.run(0xE871, r, pic, 0, 0, 0, bank=6); r = bytearray(c.ram); r[0xF1], r[0xF2] = 0, 2; c.run(0xEEE4, r, 0, 0, 0, 0, bank=6); r = bytearray(c.ram); e_end = r[0xF4]
    c.run(0xC81A, r, 0, 0, 0, 0, bank=6); r = bytearray(c.ram)
    out = []
    for i in range(64):
        y, t, a, x = r[0x700+4*i:0x704+4*i]
        if y >= 0xEF: continue
        o = "enemy" if p_end <= 4*i < e_end else "blade" if t in BLADE else "Strider"
        out.append((o, y, x))
    return out, r
def seen(sp):
    tot, vis = {}, {}
    for l in range(240):
        k = 0
        for o, y, x in sp:
            if y <= l < y + 8: k += 1; tot[o] = tot.get(o, 0) + 1; vis[o] = vis.get(o, 0) + (k <= 8)
    return tot, vis
print("enemy picture %02X, %d sprites" % (pic, npic))
for duck in (0, 1):
    for dist in (36, 48):
        T, V = {}, {}; worst = {}; ram = bytearray(0x800); row = {"Strider": [], "blade": [], "enemy": []}
        for step in range(1, 9):
            sp, ram = frame(step, duck, 40 + step, dist, ram); t, v = seen(sp)
            for o in row: row[o].append("%3d" % round(100 * v.get(o, 0) / t[o]) if o in t else "  -"); 
        print("%s, enemy %d px away: percent visible in steps 1-8" % ("ducking " if duck else "standing", dist))
        for o in row: print("   %-8s %s" % (o, " ".join(row[o])))
