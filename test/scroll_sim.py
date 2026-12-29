"""scroll_sim.py <rom> : drives only the scroll routine ($CE9C) with camera steps and shows which level row it loads"""
import sys
src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
rom = open(sys.argv[1], "rb").read()[16:]; c = Cpu(rom, rom)
b4 = rom[4*0x4000:5*0x4000]; rd = lambda a: b4[a-0x8000]
MAP, BLK, SCR = 0x815A, 0x859A, 0x8B3A
def tile(x, y):
    pg, yy = divmod(y, 240)
    if not 0 <= pg < 8: return None
    scr = rd(MAP + pg*8 + (x >> 8 & 7)); blk = rd(SCR + scr*64 + (yy >> 2 & 0x38) + (x >> 5 & 7)); m = rd(BLK + blk*5 + (yy >> 3 & 2) + (x >> 4 & 1))
    return (m*4 + (2 if x & 8 else 0) + (1 if yy & 8 else 0)) & 255
ram = bytearray(0x800)
def w16(a, v): ram[a], ram[a+1] = v & 255, v >> 8
def start(cx, cy):
    global ram
    ram = bytearray(0x800); w16(0xA7, MAP); w16(0xCC, BLK); w16(0xCE, SCR); ram[0xCB] = 0
    ram[0xA2], ram[0xA3], ram[0xA5], ram[0xA6] = cx & 255, cx >> 8, cy % 240, cy // 240; ram[0xA0] = 0x88
def event(e):
    global ram
    ram[0x517] = e; c.run(0xCE9C, ram, 0, 0, 0, 0, bank=4); ram = bytearray(c.ram); out = []
    for q in (0x134, 0x194):
        if ram[q]:
            col = ram[q] & 4; adr = ram[q+1] | ram[q+2] << 8; n = ram[q+3]; t = list(ram[q+4:q+4+n]); out.append((col, adr, n, t))
    attr = [(ram[a], ram[a+1], ram[a+2], ram[a+3]) for a in (0x158, 0x1B8) if ram[a]]
    for a in (0x134, 0x194, 0x158, 0x1B8): ram[a] = 0
    ram[0xAD] = 0
    return out, attr
def which_row(adr, t, cx):          # which level row has these tiles? try the nametable row in every page
    r = (adr & 0x3FF) >> 5; x0 = (cx & ~255) if ((adr >> 10 & 1) == (cx >> 8 & 1)) else (cx & ~255) + 256
    return r, [pg*240 + r*8 for pg in range(8) if all(tile(x0 + 8*i, pg*240 + r*8) == v for i, v in enumerate(t))]
if __name__ == "__main__":
    def show(cx, cy, evs):
        start(cx, cy); print("camera starts at %d,%d" % (cx, cy))
        for e in evs:
            out, at = event(e); s = []
            for col, adr, n, t in out:
                if not col: r, rows = which_row(adr, t, cx); s.append("nametable row %d <- level line %s" % (r, rows))
                else: s.append("column at %04X, %d tiles" % (adr, n))
            print("  event %02X -> A5 %3d page %d | %s | colours %s" % (e, ram[0xA5], ram[0xA6], "; ".join(s) or "nothing", ["%02X@%02X%02X x%d" % (a, h, l, n) for a, l, h, n in at]))
    show(0, 1480, [2, 2, 2, 0x82, 0x82, 0x82, 2, 2])
    show(0, 720, [2, 2, 0x82, 0x82, 0x82]); show(0, 720, [1, 1, 1])
