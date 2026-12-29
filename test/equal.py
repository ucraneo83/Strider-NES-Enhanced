"""equal.py <original.nes> <new.nes> [rounds]: the rewritten routines against the originals.
A small 6502 runs both on the same random memory and compares registers, memory, bank and cycles."""
import random, sys
OPS = {}
def d(s, mode):
    for p in s.split():
        o, n = p.split(":"); OPS[int(o, 16)] = (n, mode)
d("69:adc 29:and c9:cmp e0:cpx c0:cpy 49:eor a9:lda a2:ldx a0:ldy 09:ora e9:sbc", "imm")
d("65:adc 25:and 06:asl 24:bit c5:cmp e4:cpx c4:cpy c6:dec 45:eor e6:inc a5:lda a6:ldx a4:ldy 46:lsr 05:ora 26:rol 66:ror e5:sbc 85:sta 86:stx 84:sty", "zp")
d("75:adc 35:and d5:cmp d6:dec 55:eor f6:inc b5:lda b4:ldy 15:ora f5:sbc 95:sta 94:sty", "zpx")
d("6d:adc 2d:and 0e:asl 2c:bit cd:cmp ec:cpx cc:cpy ce:dec 4d:eor ee:inc 4c:jmp 20:jsr ad:lda ae:ldx ac:ldy 4e:lsr 0d:ora 2e:rol 6e:ror ed:sbc 8d:sta 8e:stx 8c:sty", "abs")
d("7d:adc 3d:and dd:cmp de:dec 5d:eor fe:inc bd:lda bc:ldy 1d:ora fd:sbc 9d:sta", "abx")
d("79:adc 39:and d9:cmp 59:eor b9:lda be:ldx 19:ora f9:sbc 99:sta", "aby")
d("71:adc 31:and d1:cmp 51:eor b1:lda 11:ora f1:sbc 91:sta", "izy")
d("90:bcc b0:bcs f0:beq 30:bmi d0:bne 10:bpl 50:bvc 70:bvs", "rel")
d("0a:asl 4a:lsr 2a:rol 6a:ror", "acc")
d("18:clc b8:clv ca:dex 88:dey e8:inx c8:iny ea:nop 48:pha 08:php 68:pla 28:plp 60:rts 38:sec aa:tax a8:tay 8a:txa 98:tya", "imp")
CYC = dict(imm=2, zp=3, zpx=4, abs=4, abx=4, aby=4, izy=5, rel=2, acc=2, imp=2)
BR = dict(bcc=("C", 0), bcs=("C", 1), beq=("Z", 1), bne=("Z", 0), bmi=("N", 1), bpl=("N", 0), bvc=("V", 0), bvs=("V", 1))

class Cpu:
    def __init__(s, rom, data): s.rom = rom; s.data = data      # data: what (zp),y reads from ROM. Random
                                                                # pointers can reach code, which differs
    def rd(s, a):
        if a < 0x2000: return s.ram[a & 0x7FF]
        if a >= 0xC000: return s.rom[0x3C000 + a - 0xC000]
        if a >= 0x8000: return s.rom[s.bank * 0x4000 + a - 0x8000]
        if a in (0x4016, 0x4017):
            p = a - 0x4016; k = s.pos[p]; s.pos[p] += 1
            return 0x40 | (s.pads[p] >> (7 - k) & 1 if k < 8 else 1) | (s.exp[p] >> (7 - k) & 1 if k < 8 else 0) << 1
        if a == 0x2002: return 0
        raise Exception("read %04X at %04X" % (a, s.pc))
    def wr(s, a, v):
        if a < 0x800: s.ram[a] = v; return
        if a == 0x4016:
            if v & 1: s.pos = [0, 0]
            return
        if a >= 0xE000:                               # MMC1 PRG register, five one-bit writes
            s.sh.append(v & 1)
            if len(s.sh) == 5: s.bank = sum(b << i for i, b in enumerate(s.sh)) & 15; s.sh = []; s.sw += 1
            return
        raise Exception("write %04X at %04X" % (a, s.pc))
    def nz(s, v): s.N = v >> 7; s.Z = int(v == 0); return v
    def run(s, pc, ram, a, x, y, c, bank=1, limit=60000):
        s.ram = bytearray(ram); s.A, s.X, s.Y, s.C = a, x, y, c; s.N = s.Z = s.V = 0; s.bank = bank; s.sh = []; s.sw = 0
        s.S = 0xE0; s.pos = [0, 0]; s.cyc = 0; s.pc = pc; s.push(0xFF); s.push(0xFE)
        while s.pc != 0xFFFF:
            s.step()
            if s.cyc > limit: raise Exception("endless at %04X" % s.pc)
        return s
    def push(s, v): s.ram[0x100 + s.S] = v; s.S = s.S - 1 & 255
    def pull(s): s.S = s.S + 1 & 255; return s.ram[0x100 + s.S]
    def step(s):
        op = s.rd(s.pc); n, m = OPS[op]; p = s.pc; s.cyc += CYC[m]
        if m in ("imp", "acc"): s.pc += 1; ad = None
        elif m in ("abs", "abx", "aby"):
            b = s.rd(p+1) | s.rd(p+2) << 8; s.pc += 3; ad = b + (s.X if m == "abx" else s.Y if m == "aby" else 0) & 0xFFFF
            if m != "abs" and n != "sta" and ad >> 8 != b >> 8: s.cyc += 1
            if m != "abs" and n == "sta": s.cyc += 1
        elif m == "imm": ad = p + 1; s.pc += 2
        elif m == "rel": ad = (p + 2 + (s.rd(p+1) ^ 128) - 128) & 0xFFFF; s.pc += 2
        else:
            z = s.rd(p+1); s.pc += 2
            if m == "zp": ad = z
            elif m == "zpx": ad = z + s.X & 255
            else:
                b = s.ram[z] | s.ram[z+1 & 255] << 8; ad = b + s.Y & 0xFFFF
                if n == "sta" or ad >> 8 != b >> 8: s.cyc += 1
        if n in BR:
            f, w = BR[n]
            if getattr(s, f) == w: s.cyc += 1 + ((p + 2) >> 8 != ad >> 8); s.pc = ad
        elif m == "izy" and n in ("lda", "adc") and ad >= 0x8000:
            v = s.data[0x3C000 + ad - 0xC000 if ad >= 0xC000 else s.bank * 0x4000 + ad - 0x8000]
            if n == "lda": s.A = s.nz(v)
            else: t = s.A + v + s.C; s.V = (~(s.A ^ v) & (s.A ^ t)) >> 7 & 1; s.C = t >> 8; s.A = s.nz(t & 255)
        elif n == "lda": s.A = s.nz(s.rd(ad))
        elif n == "ldx": s.X = s.nz(s.rd(ad))
        elif n == "ldy": s.Y = s.nz(s.rd(ad))
        elif n == "sta": s.wr(ad, s.A)
        elif n == "stx": s.wr(ad, s.X)
        elif n == "sty": s.wr(ad, s.Y)
        elif n == "and": s.A = s.nz(s.A & s.rd(ad))
        elif n == "ora": s.A = s.nz(s.A | s.rd(ad))
        elif n == "eor": s.A = s.nz(s.A ^ s.rd(ad))
        elif n in ("adc", "sbc"):
            v = s.rd(ad) ^ (255 if n == "sbc" else 0); t = s.A + v + s.C
            s.V = (~(s.A ^ v) & (s.A ^ t)) >> 7 & 1; s.C = t >> 8; s.A = s.nz(t & 255)
        elif n in ("cmp", "cpx", "cpy"):
            r = dict(cmp=s.A, cpx=s.X, cpy=s.Y)[n]; t = r - s.rd(ad); s.C = int(t >= 0); s.nz(t & 255)
        elif n == "bit": v = s.rd(ad); s.N = v >> 7; s.V = v >> 6 & 1; s.Z = int(not v & s.A)
        elif n in ("inc", "dec"): s.cyc += 2; s.wr(ad, s.nz(s.rd(ad) + (1 if n == "inc" else -1) & 255))
        elif n in ("asl", "lsr", "rol", "ror"):
            v = s.A if m == "acc" else s.rd(ad); c = s.C
            if n in ("asl", "rol"): s.C = v >> 7; v = v << 1 & 255 | (c if n == "rol" else 0)
            else: s.C = v & 1; v = v >> 1 | (c << 7 if n == "ror" else 0)
            s.nz(v)
            if m == "acc": s.A = v
            else: s.cyc += 2; s.wr(ad, v)
        elif n == "jmp": s.cyc -= 1; s.pc = ad
        elif n == "jsr": s.cyc += 2; s.push(p + 2 >> 8); s.push(p + 2 & 255); s.pc = ad
        elif n == "rts": s.cyc += 4; s.pc = (s.pull() | s.pull() << 8) + 1
        elif n == "pha": s.cyc += 1; s.push(s.A)
        elif n == "pla": s.cyc += 2; s.A = s.nz(s.pull())
        elif n == "php": s.cyc += 1; s.push(s.N << 7 | s.V << 6 | 0x30 | s.Z << 1 | s.C)
        elif n == "plp": s.cyc += 2; v = s.pull(); s.N, s.V, s.Z, s.C = v >> 7, v >> 6 & 1, v >> 1 & 1, v & 1
        elif n == "tax": s.X = s.nz(s.A)
        elif n == "tay": s.Y = s.nz(s.A)
        elif n == "txa": s.A = s.nz(s.X)
        elif n == "tya": s.A = s.nz(s.Y)
        elif n == "inx": s.X = s.nz(s.X + 1 & 255)
        elif n == "iny": s.Y = s.nz(s.Y + 1 & 255)
        elif n == "dex": s.X = s.nz(s.X - 1 & 255)
        elif n == "dey": s.Y = s.nz(s.Y - 1 & 255)
        elif n == "clc": s.C = 0
        elif n == "sec": s.C = 1
        elif n == "clv": s.V = 0
        elif n == "nop": pass
        else: raise Exception(n)

old, new = (Cpu(open(p, "rb").read()[16:], open(sys.argv[1], "rb").read()[16:]) for p in sys.argv[1:3])
R = int(sys.argv[3]) if len(sys.argv) > 3 else 2000
rnd = random.Random(1989); bad = 0
def ram():
    r = bytearray(rnd.randbytes(0x800)); return r
def w16(r, a, v): r[a], r[a+1] = v & 255, v >> 8

def compare(name, pc, setup, scratch=(), regs="AXYC", bank=1, rounds=R, pcn=None, tail=False):
    """scratch: zero page bytes that may differ, because nothing reads them afterwards"""
    global bad
    co = cn = 0; fails = 0
    for i in range(rounds):
        r = ram(); a, x, y, c = (rnd.randrange(256) for _ in "axy"), 0, 0, 0
        a, x, y = a; c = rnd.randrange(2)
        z = setup(r)
        if z: a, x, y = z.get("a", a), z.get("x", x), z.get("y", y)
        for m in (old, new): m.pads = [rnd.randrange(256), rnd.randrange(256)] if m is old else old.pads; m.exp = [rnd.choice((0, 0, 0, rnd.randrange(256))) for _ in "ab"] if m is old else old.exp
        old.run(pc, r, a, x, y, c, bank); new.run(pcn or pc, r, a, x, y, c, bank)
        dm = [k for k in range(0x800) if old.ram[k] != new.ram[k] and k not in scratch and not 0x1A0 <= k <= 0x1E0]
        if tail: n4 = old.ram[0xF4]; dm = [k for k in dm if not (0x700 + n4 <= k < 0x800 and k & 3 and old.ram[k & ~3] >= 0xEF and new.ram[k & ~3] >= 0xEF)]   # a hidden place behind the list
        dr = [f for f in regs if getattr(old, f) != getattr(new, f)]
        if dm or dr or old.bank != new.bank:
            fails += 1
            if fails == 1: print("  first difference:", ["%03X" % k for k in dm[:8]], dr, old.bank, new.bank)
        co += old.cyc; cn += new.cyc
    bad += fails
    print("%-34s %5d states, %4d differ, cycles %6.0f -> %6.0f (%+.0f%%)" % (name, rounds, fails, co/rounds, cn/rounds, 100*(cn-co)/co))

compare("controllers $C386", 0xC386, lambda r: None, scratch=(7, 8, 0x48), regs="")   # $48: the second pad, not used by the game
def hide(r):
    n = rnd.choice((0, rnd.randrange(64), rnd.randrange(64))); r[0xF4] = n * 4; r[0xFD] = rnd.choice((n, n + 9, 0x40 + rnd.randrange(20))); r[0xFF] = rnd.choice((0, 0, 0, 5)); r[0x4CA] = 0; r[0x5B5] = 0
compare("hide sprites $C81A", 0xC81A, hide, regs="")
MAPS = []                                             # the real maps: random ones would have tile numbers no stage has
for s_ in range(11):
    e_ = 0x3C000 + 0xD41 + 8*(s_ + 1); f_ = old.rom; k_ = (f_[0x3C000 + 0xE19 + s_] + 8) & 15; q_ = [f_[e_ + i] | f_[e_ + i + 1] << 8 for i in (0, 2, 4)]
    MAPS.append([f_[k_*0x4000 + (p & 0x3FFF)] | f_[k_*0x4000 + (p & 0x3FFF) + 1] << 8 for p in q_])
def look(r):
    st = rnd.randrange(11); r[0xCB] = st; t = old.rom[0x3C000 + 0xE19 + st]
    for a, v in zip((0xA7, 0xCC, 0xCE), MAPS[st]): w16(r, a, v)
    r[0x53C] &= 7; r[0x53F] %= 11
    for k in range(0x600, 0x700): r[k] &= 31           # tile types: the shape table has 32 pairs
    for k in (*range(0x5A5, 0x5B5), *range(0x640, 0x650)): r[k] = 0xFF          # nothing remembered
    if rnd.randrange(3): w16(r, 0xF1, 0x500)
    else: r[0xF1] = rnd.randrange(0, 0xE0, 0x20); r[0xF2] = 2; x = r[0xF1]; r[0x209 + x] &= 7; r[0x20C + x] %= 11; return dict(x=x)
    return dict(x=0)
compare("tile look-up $DFB8", 0xDFB8, look, scratch=set(range(0x583, 0x5B6)) | set(range(0x640, 0x650)) | set(range(0x4E5, 0x4F6)) | {0x518, 0, 1, 2}, regs="AXYCZN")
compare("tile at the side $DF1E", 0xDF1E, look, scratch=set(range(0x583, 0x5B6)) | set(range(0x640, 0x650)) | set(range(0x4E5, 0x4F6)) | {0x518, 0, 1, 2}, regs="AXYCZN")     # remembered answers: cache_walk.py; who reads the scratch: live.py
def trig(r):
    st = rnd.randrange(11); r[0xCB] = st
    t = 0x4000 + rnd.choice((0x1F51, 0x1F67)) + st * 2; w16(r, 9, old.rom[t] | old.rom[t+1] << 8)
    r[0x521] = rnd.randrange(8); r[0x523] = rnd.randrange(8)
    if rnd.randrange(4):                              # stand on a real entry
        p = r[9] | r[10] << 8; e = []
        while 0x8000 <= p < 0xBFFE and old.rom[0x4000 + p - 0x8000] != 0xFF and len(e) < 120: e.append(p); p += 2
        if e:
            p = rnd.choice(e); a, b = old.rom[0x4000 + p - 0x8000], old.rom[0x4001 + p - 0x8000]
            r[0x521], r[0x523] = a >> 4 & 7, a & 7; r[0x520] = (b & 0xF0) + rnd.randrange(-3, 36) & 255; r[0x522] = ((b << 4) & 0xF0) + rnd.randrange(-3, 36) & 255
    return dict(y=0)
OPS_LOOP = None
# the original has no single routine for the search, so a copy of its loop is run from spare RAM-like ROM
stub = bytes.fromhex("b109c9fff00a20309e9006c8c84cc0bf 38 60".replace(" ", ""))
def patch(rom, code, at=0x4000 + 0x3FC0): r = bytearray(rom); r[at:at+len(code)] = code; return bytes(r)
so, sn = old.rom, new.rom
old.rom = patch(old.rom, stub); new.rom = patch(new.rom, bytes.fromhex("4c309e"))
compare("trigger list $9E30", 0xBFC0, trig, scratch=(0, 1, 2, 7, 8), regs="C")
def trig_hit(r): z = trig(r); return z
save = []
for i in range(R * 2):                                # on a hit the position and the entry must agree too
    r = ram(); z = trig(r); old.run(0xBFC0, r, 0, 0, 0, 0); new.run(0xBFC0, r, 0, 0, 0, 0)
    if not old.C:
        save.append((old.Y, old.ram[0], old.ram[1]) == (new.Y, new.ram[0], new.ram[1]))
print("%-34s %5d hits, %4d differ" % ("  entry and position on a hit", len(save), save.count(False))); bad += save.count(False)
old.rom, new.rom = so, sn
# real sprite descriptions: collect pointers from the animation tables of bank 2
def ptrs():
    out = []
    for t in range(0x8002, 0x8600, 2):
        p = old.rom[0x8000 + t - 0x8000] | old.rom[0x8001 + t - 0x8000] << 8
        if 0x8600 <= p < 0xBE00: out.append(p)
    return out
P = ptrs()
def draw(r):
    p = rnd.choice(P); r[0xF1], r[0xF2] = rnd.choice(((0, 5), (rnd.randrange(0, 0xE0, 0x20), 2)))
    b = r[0xF1] | r[0xF2] << 8; r[b + 0x10] = p & 255; r[b + 0x11] = p >> 8 & 0x3F | rnd.choice((0x80, 0xC0, 0x80, 0x00, 0x40)); r[0x4A0] &= 0xFB
    r[0xF4] = rnd.randrange(64) * 4; r[0xFD] = rnd.randrange(0x40); r[0xF5] = 7
compare("draw an object $EEE4", 0xEEE4, draw, scratch=(0x0B, 0x0C, 0x0D, 0x0E, 0x10, 0x1B), regs="XAZ", tail=True)   # nothing else reads these
def column(r):
    for a in (0xCC,): w16(r, a, rnd.randrange(0x8000, 0xB000))
    r[2] = rnd.choice((0, 1, 16)); r[7] = rnd.randrange(16); return dict(x=rnd.randrange(0, 32, 2))
L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open("build/u/s.lbl")}      # these four have moved
if "columnCopy1" not in L: R0 = bad; print("map rows and columns: rows.py"); print("ALL THE SAME" if not bad else "%d DIFFERENCES" % bad); sys.exit(bad > 0)
for a, n in ((0xD973, "columnCopy1"), (0xD999, "columnCopy2"), (0xD9BF, "rowCopy1"), (0xD9E5, "rowCopy2")): compare("map block $%04X" % a, a, column, regs="XA", pcn=L[n])
w = 0
def whole(r):
    look(r); r[0x517] = rnd.choice((1, 0x80, 2, 0x82, 0x81)); r[0xD6] = r[0x517]
for a in (0xD81F, 0xD872, 0xD8D5): compare("map column or row $%04X" % a, a, whole, regs="")
print("ALL THE SAME" if not bad else "%d DIFFERENCES" % bad); sys.exit(bool(bad))
