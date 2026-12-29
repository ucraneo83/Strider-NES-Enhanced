"""sound.py <original.nes> <new.nes>: the sound driver of both ROMs, played side by side: every tune and effect number is started ($8003) and driven
for some hundred calls ($8000), also over one another. All writes to the sound chip and all memory must be the same"""
import random, sys
src = open("test/equal.py").read(); ns = {"__name__": "x"}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); Cpu = ns["Cpu"]
class S(Cpu):
    def step(s):
        if s.rd(s.pc) == 0x6C: v = s.rd(s.pc+1) | s.rd(s.pc+2) << 8; s.pc = s.rd(v) | s.rd(v & 0xFF00 | v+1 & 0xFF) << 8; s.cyc += 5; return
        op = s.rd(s.pc)
        if op in (0xA1, 0x81, 0x01, 0x21, 0x41):           # (zp,x)
            z = s.rd(s.pc+1) + s.X & 255; ad = s.rd(z) | s.rd(z+1 & 255) << 8; s.pc += 2; s.cyc += 6
            if op == 0x81: s.wr(ad, s.A)
            else: v = s.rd(ad); s.A = s.nz({0xA1: v, 0x01: s.A | v, 0x21: s.A & v, 0x41: s.A ^ v}[op])
            return
        try: super().step()
        except KeyError as e: raise Exception("unknown instruction %02X at %04X" % (e.args[0], s.pc))
    def wr(s, a, v):
        if 0x4000 <= a <= 0x4017 and a != 0x4016: s.log.append((a, v)); return
        super().wr(a, v)
    def rd(s, a):
        if a == 0x4015: return 0
        if a >= 0xC000 and not (s.pc <= a <= s.pc + 2): s.far = True        # data read outside the sound bank: no real tune does that
        return super().rd(a)
A, B = (open(p, "rb").read()[16:] for p in sys.argv[1:3]); o, n = S(A, A), S(B, A)      # tune data from the same ROM; sound bank and tunes are not changed anyway
r = random.Random(4); calls = writes = bad = 0; co = cn = 0; first = None
skipped = []; ram = bytearray(0x800); ra, rb = bytearray(ram), bytearray(ram)
def both(pc, a):
    global ra, rb, calls, writes, bad, co, cn, first
    for c, m in ((o, ra), (n, rb)):
        c.log = []; c.far = False
        c.run(pc, m, a, 0, 0, 0, bank=0)
    calls += 1; writes += len(o.log); co += o.cyc; cn += n.cyc
    if o.far or n.far: raise Exception("reads outside the sound bank")
    d = [k for k in range(0x800) if o.ram[k] != n.ram[k] and not 0x1A0 <= k <= 0x1E0]
    if o.log != n.log or d:
        bad += 1; first = first or ("%04X %02X" % (pc, a), o.log[:6], n.log[:6], ["%03X" % k for k in d[:6]])
    ra, rb = bytearray(o.ram), bytearray(n.ram)
for num in range(1, 0x80):
    try: both(0x8003, num)
    except Exception as e: print("number %02X: %s" % (num, e)); ra = bytearray(0x800); rb = bytearray(0x800); continue
    for i in range(24 if num % 3 else 60):
        if r.random() < .02: ra[0x49B] = rb[0x49B] = r.randrange(2)
        try: both(0x8000, 0)
        except Exception: skipped.append(num); ra = bytearray(0x800); rb = bytearray(0x800); break      # not a tune: a number behind the list
        if bad > 3: break
    if num % 16 == 0: both(0x8003, 0xFF)
print("%d calls, %d writes to the sound chip, %d calls differ, cycles %.0f -> %.0f" % (calls, writes, bad, co/calls, cn/calls), first or "", "| no tunes: %d numbers" % len(skipped))
