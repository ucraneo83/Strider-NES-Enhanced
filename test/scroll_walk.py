"""scroll_walk.py <rom> [steps] [seed]: moves the camera about at random with the game's own code (movement $8C03, screen
update $CE9C, interrupt part $C96B) and compares every visible tile with the level after each frame."""
import random, sys
src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
class Nes(Cpu):
    def __init__(s, rom): super().__init__(rom, rom); s.vram = bytearray(0x800); s.adr = 0; s.inc = 1
    def rd(s, a): return 0 if a == 0x2002 else super().rd(a)
    def wr(s, a, v):
        if a == 0x2000: s.inc = 32 if v & 4 else 1
        elif a == 0x2006: s.adr = (s.adr << 8 | v) & 0xFFFF
        elif a == 0x2007:
            if 0x2000 <= s.adr & 0x3FFF < 0x3000: s.vram[s.adr & 0x7FF] = v
            s.adr += s.inc
        elif a == 0x2001 or a == 0x2005: pass
        else: super().wr(a, v)
rom = open(sys.argv[1], "rb").read()[16:]; c = Nes(rom); b4 = rom[0x10000:0x14000]; rd = lambda a: b4[a-0x8000]
MAP, BLK, SCR = 0x815A, 0x859A, 0x8B3A
def meta(x, y):
    pg, yy = divmod(y, 240); scr = rd(MAP + pg*8 + (x >> 8 & 7)); blk = rd(SCR + scr*64 + (yy >> 2 & 0x38) + (x >> 5 & 7))
    return blk, rd(BLK + blk*5 + (yy >> 3 & 2) + (x >> 4 & 1)), yy
def tile(x, y): b, m, yy = meta(x, y); return (m*4 + (2 if x & 8 else 0) + (1 if yy & 8 else 0)) & 255
def colour(x, y): b, m, yy = meta(x, y); return rd(BLK + b*5 + 4) >> ((yy >> 3 & 2) + (x >> 4 & 1)) * 2 & 3
def walk(steps, seed, cx=512, cy=720):
    r = random.Random(seed); ram = bytearray(0x800); w = lambda a, v: ram.__setitem__(slice(a, a+2), bytes((v & 255, v >> 8)))
    w(0xA7, MAP); w(0xCC, BLK); w(0xCE, SCR); ram[0xA0] = 0x88; ram[0x45] = 0x90; ram[0x46] = 0x18
    ram[0xA2], ram[0xA3], ram[0xA5], ram[0xA6] = cx & 255, cx >> 8, cy % 240, cy // 240; ram[0x53A:0x540] = ram[0xA1:0xA7]
    for y in range(240):                                    # the screen as the level loader leaves it
        for x in range(0, 512, 8):
            wx, wy = cx + ((x - cx) & 511), cy + ((y - cy) % 240); wx = wx if wx < 2048 else wx - 512
            c.vram[(x & 256) * 4 + (y >> 3) * 32 + (x >> 3 & 31)] = tile(wx, wy)
    for ay in range(8):
        for ax in range(16):
            v = 0
            for q in range(4):
                x, y = ax*32 + (q & 1)*16, ay*32 + (q >> 1)*16
                if y < 240: wx = cx + ((x - cx) & 511); wx = wx if wx < 2048 else wx - 512; v |= colour(wx, cy + ((y - cy) % 240)) << 2*q
            c.vram[(ax & 8) * 128 + 0x3C0 + ay*8 + (ax & 7)] = v
    for i in range(64):                                     # the game keeps a copy of the colours of both halves
        ram[0x680 + i] = c.vram[(cx >> 8 & 1) * 0x400 + 0x3C0 + i]; ram[0x6C0 + i] = c.vram[(~cx >> 8 & 1) * 0x400 + 0x3C0 + i]
    st = dict(rest=0, restbad=0, move=0, movebad=0, worst=0, restcol=0); rows = {}; crow, ccol = {}, {}
    vx = vy = 0; left = 0
    for f in range(steps):
        if left == 0: left = r.randrange(4, 26); vx, vy = r.choice(((0, 0), (0, 0), (384, 0), (-384, 0), (0, 700), (0, -700), (0, 1100), (0, -1100), (300, 500), (-300, -500)))
        left -= 1
        px = ram[0x53B] + 256*ram[0x53C]; py = ram[0x53E] + 240*ram[0x53F]
        if left == 0:                                       # every move ends on a multiple of 8, like walking on a floor
            k = (py & 7) * 256 + ram[0x53D]; ux, uy = 0, (0 if k == 0 else (0x800 - k if k > 0x400 else -k))
        else: ux, uy = vx, vy
        if not 100 < px + ux/256 < 1500: ux = 0
        if not 300 < py + uy/256 < 1400 : uy = 0 if left else uy
        ram[0x512], ram[0x513] = ux & 255, ux >> 8 & 255; ram[0x514], ram[0x515] = uy & 255, uy >> 8 & 255
        c.run(0x8C03, ram, 0, 0, 0, 0, bank=1); ram = bytearray(c.ram)
        c.run(0xCE9C, ram, 0, 0, 0, 0, bank=4); ram = bytearray(c.ram); ram[0x517] = 0
        for a in (0x158, 0x1B8):
            if ram[a] & 0x80: ram[a] |= 0x40
        c.inc = 1; c.run(0xC96B, ram, 0, 0, 0, 0, bank=4); ram = bytearray(c.ram); ram[0xAD] &= 0x7F if False else 0xFF
        cx, cy = ram[0x53B] + 256*ram[0x53C], ram[0x53E] + 240*ram[0x53F]
        bad = 0; col = 0
        for sy in range(0, 240, 1 if cy & 7 else 8):
            n = sum(c.vram[(x & 256) * 4 + ((cy + sy) % 240 >> 3) * 32 + (x >> 3 & 31)] != tile(x, cy + sy) for x in range(cx + 12, cx + 248, 24))
            if n: bad += 1 if cy & 7 else 8; rows[sy] = rows.get(sy, 0) + 1
        if cy & 15 == 0:
            for sy in range(0, 240, 16):
                for x in range(cx + 20, cx + 240, 16):
                    y = (cy + sy) % 240; v = c.vram[(x & 256) * 4 + 0x3C0 + (y >> 5) * 8 + (x >> 5 & 7)] >> ((y >> 3 & 2) + (x >> 4 & 1)) * 2 & 3
                    if v != colour(x, cy + sy): col += 1; crow[(sy, cy & 31)] = crow.get((sy, cy & 31), 0) + 1; ccol[(x & 31) >> 4] = ccol.get((x & 31) >> 4, 0) + 1
        cl = 0                                              # lines with a wrong colour, whatever the camera height
        for sy in range(0, 240, 2):
            y = (cy + sy) % 240
            if any((c.vram[(x & 256) * 4 + 0x3C0 + (y >> 5) * 8 + (x >> 5 & 7)] >> ((y >> 3 & 2) + (x >> 4 & 1)) * 2 & 3) != colour(x, cy + sy) for x in range(cx + 20, cx + 240, 32)): cl += 2
        st["collines"] = st.get("collines", 0) + cl
        idle = ux == uy == 0
        k = "rest" if idle and cy & 7 == 0 else "move"
        st[k] += 1
        if bad: st[k + "bad"] += 1; st["worst"] = max(st["worst"], bad)
        if col and idle and cy & 15 == 0: st["restcol"] += 1
    if "-c" in sys.argv: print("   colours wrong at (screen line, camera line & 31):", sorted(crow.items(), key=lambda t: -t[1])[:12], "half of the 32 px block:", ccol)
    return st, rows
steps = int(sys.argv[2]) if len(sys.argv) > 2 else 400; seeds = [int(sys.argv[3])] if len(sys.argv) > 3 and sys.argv[3] != "-c" else (1, 2, 3)
for sd in seeds:
    st, rows = walk(steps, sd); top = sum(v for k, v in rows.items() if k < 16); bot = sum(v for k, v in rows.items() if k >= 224); mid = sum(rows.values()) - top - bot
    print("lines with a wrong colour, all pictures together: %d" % st["collines"])
    print("walk %d: at rest %d frames, wrong tiles in %d, wrong colours in %d | moving %d, wrong in %d, at most %d lines | lines wrong at the top %d, bottom %d, between %d" % (sd, st["rest"], st["restbad"], st["restcol"], st["move"], st["movebad"], st["worst"], top, bot, mid))
