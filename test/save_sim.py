"""save_sim.py <original.nes> <plus.nes> <labels>: the save code in a small 6502. The power is cut after every single write
to the save memory, copies are damaged, slots are erased; what a slot gives back must always be one whole, right state."""
import random, sys
src = open("test/equal.py").read(); ns = {}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns)
class Cut(Exception): pass
class Cpu(ns["Cpu"]):
    wram = bytearray(0x2000); cut = None; n = m = 0
    def rd(s, a): return s.wram[a - 0x6000] if 0x6000 <= a < 0x8000 else super().rd(a)
    def wr(s, a, v):
        if a == 0x2000: return                               # the interrupt is off while the arrow is unpacked
        if 0x6000 <= a < 0x8000:
            if s.cut is not None and s.n == s.cut: raise Cut()
            s.n += 1; s.m += a < 0x6030; s.wram[a - 0x6000] = v        # m: writes to the slots
        else: super().wr(a, v)
orig, rom = (open(p, "rb").read()[16:] for p in sys.argv[1:3])
L = {l.split()[2][1:]: int(l.split()[1], 16) for l in open(sys.argv[3])}
c = Cpu(rom, rom); R = random.Random(5); bad = 0
def fail(*a):
    global bad; bad += 1
    if bad < 15: print("WRONG", *a)
c.wram = bytearray(0x2000); c.cut = None; c.run(L["arrowLoad"], bytes(0x800), 0, 0, 0, 0, bank=13, limit=5000000); ARROW = bytes(c.wram[0x800:0xB00])       # what the title puts there
def call(name, ram, wram, cut=None, x=0, bank=6 + 8):
    """returns the memory after the call; on a cut only the save memory counts"""
    c.wram = bytearray(wram); c.wram[0x800:0xB00] = ARROW; c.cut, c.n = cut, 0; c.m = 0; r = bytearray(ram); r[0x5E] = bank - 8 & 255
    try: c.run(L[name], r, 1, x, 3, R.getrandbits(1), bank=bank)
    except Cut: return None, bytearray(c.wram)
    if c.bank != bank or c.S != 0xE0: fail(name, "bank or stack", c.bank, c.S)
    return bytearray(c.ram), bytearray(c.wram)
KEEP = {"checkSave": {0x4FC, 0x4FD}}
def progress(): return bytes([R.randrange(10), R.getrandbits(8) | 0x80, R.getrandbits(8) & 0xE3, R.getrandbits(8) & 0xFC, R.getrandbits(8) & 0xFC])
def play(p, active=1): r = bytearray(R.randbytes(0x800)); r[0x48B:0x490] = p; r[0x4FC] = active; return r
def load(w, slot):
    """GAME START on a slot: the progress it gives"""
    w = bytearray(w); w[0x31] = slot; w0 = bytes(w); r = bytearray(R.randbytes(0x800)); r[0x5C] = 0; r[0x4FC] = 0
    c.wram = w; c.cut = None; c.n = 0; r[0x5E] = 6; c.run(L["callSave"], r, 0, (L["begin"] - 1) & 255, 0, 0, bank=14)
    if c.ram[0x4FC] != 1: fail("begin does not switch saving on")
    if c.wram[:0x30] != w0[:0x30]: fail("begin changes the slots")
    return bytes(c.ram[0x48B:0x490])
def save(w, slot, p, cut=None, active=0x80):
    w = bytearray(w); w[0x31] = slot; r = play(p, active); m, w2 = call("checkSave", r, w, cut)
    if m:
        d = [i for i in range(0x800) if m[i] != r[i] and not 0x1C0 <= i < 0x1E8 and i not in (0x4FC, 0x4FD, 0x5E)]
        if d or m[0x4FC] != 1: fail("checkSave changes memory", ["%03X" % i for i in d[:5]])
    return m, w2
EMPTY = bytes(5)
# 1. many saves over all slots, the power cut after every write
w = bytearray(R.randbytes(0x2000)); w[0:0x30] = bytes(0x30); state = [EMPTY] * 3; cuts = 0; worst = 0
for i in range(30):
    k = R.randrange(3); p = progress(); q = bytearray(p); q[0] |= R.randrange(16) << 4        # the upper half as the password screen leaves it
    n = 0
    while True:
        m, w2 = save(w, k, q, cut=n); 
        got = [load(w2, j) for j in range(3)]; want = list(state)
        if m: want[k] = p
        if got != want and not (got[k] == p and got[:k] + got[k+1:] == want[:k] + want[k+1:]): fail("cut after", n, "writes:", [g.hex() for g in got], [g.hex() for g in want])
        if not m:
            cuts += 1; p2 = progress(); m3, w3 = save(w2, k, p2)          # and the game goes on after the cut
            if load(w3, k) != p2: fail("save after a cut")
            n += 1; continue
        break
    worst = max(worst, c.cyc); m, w = save(w, k, q); worst = max(worst, c.cyc); state[k] = p
print("30 saves, power cut at %d places; longest save %d cycles" % (cuts, worst))
# 2. nothing changed: nothing written; each single change is written
quiet = 0
for i in range(60):
    k = R.randrange(3); p = progress(); m, w = save(w, k, p); r = bytearray(m); r[0x4FC] = 1; m2, w2 = call("checkSave", r, w); quiet = max(quiet, c.cyc)
    if c.m: fail("written without a change")
    for q in ([p[0] + 1 if p[0] < 9 else 8] + list(p[1:]), [p[0], p[1] ^ 1, *p[2:]], [p[0], p[1] ^ 0x10, *p[2:]], [p[0], p[1], p[2] ^ 0x20, p[3], p[4]], [*p[:3], p[3] ^ 4, p[4]], [*p[:4], p[4] ^ 0x80],
              [8, p[1] | 1, *p[2:]] if p[0] == 7 else [p[0], p[1] & ~2, p[2], p[3], p[4] & ~0x10]):
        if bytes(q) == p: continue
        r[0x48B:0x490] = bytes(q); m3, w3 = call("checkSave", r, w)
        if load(w3, k) != bytes(q): fail("change not saved", p.hex(), bytes(q).hex())
    r = bytearray(R.randbytes(0x800)); r[0x4FC] = 0; call("checkSave", r, w); off = c.cyc
    if c.m: fail("written although saving is off")
print("changes: ok; a step without a change costs %d cycles, %d with saving off" % (quiet, off))
# 3. damaged copies: any single byte of the newest copy -> the older one; both damaged -> empty
for i in range(12):
    k = R.randrange(3); a, b = progress(), progress(); m, w1 = save(w, k, a); m, w2 = save(w1, k, b); w = w2
    new = [j for j in (0, 8) if w2[k*16+j:k*16+j+8] != w1[k*16+j:k*16+j+8]][0]
    for byte in range(8):
        for bit in range(8):
            d = bytearray(w2); d[k*16+new+byte] ^= 1 << bit
            if load(d, k) != a: fail("damaged byte", byte, "bit", bit)
    d = bytearray(w2); d[k*16+R.randrange(8)] ^= 1 << R.randrange(8); d[k*16+8+R.randrange(8)] ^= 1 << R.randrange(8)
    if load(d, k) != EMPTY: fail("two damaged copies")
print("damaged copies: ok")
# 4. first start with random memory
hit = 0
for i in range(1500):
    d = bytearray(R.randbytes(0x2000)); hit += load(d, i % 3) != EMPTY
for v in (0, 0xFF): hit += any(load(bytes([v]) * 0x2000, k) != EMPTY for k in range(3))
print("random memory taken for a save: %d of 1500 (expected 0.05)" % hit); bad += hit > 1
# 5. title
def title(w, new=0, held=0, cd=77, cur=0):
    w = bytearray(w); r = bytearray(R.randbytes(0x800)); r[0x54], r[0x47], r[0x5C], r[0x4CD], r[0x51], r[0x5E] = new, held, cur, cd, 0, 6; snd = []
    c.wram = w; c.cut = None; c.n = 0
    # the sound call is watched, not run
    pc = L["titleStep"]; c.ram = r; c.A = c.X = c.Y = c.C = c.N = c.Z = c.V = 0; c.bank = 14; c.sh = []; c.sw = 0; c.S = 0xE0; c.cyc = 0; c.pc = pc; c.push(0xFF); c.push(0xFE)
    while c.pc != 0xFFFF:
        if c.pc == 0xC037: snd.append(c.A); c.pc = 0xFFFF; break
        c.step()
    if c.bank != 14: fail("title: bank")
    m = c.ram; txt = None
    if m[0x51]: txt = c.wram[(m[0x4F] | m[0x50] << 8) - 0x6000:][:m[0x51]].decode("latin1"); assert (m[0x4E], m[0x4D]) == (0x22, 0xEB)
    return m, bytearray(c.wram), txt, snd
co = ns["Cpu"](orig, orig)
r, w0, _, _ = title(bytes(0x2000)); w = bytearray(R.randbytes(0x2000)); w[:0x30] = bytes(0x30); c.wram = w
c.cut = None; c.run(L["titleStart"], R.randbytes(0x800), 0, 0, 0, 0, bank=5)
if c.wram[0x31] > 2 or c.ram[0x4FC] or c.ram[0x4CE] != 2 or any(c.ram[i] for i in (0x4D4, 0x4CD, 0x4D0, 0x501, 0x4D1, 0x4D2)): fail("titleStart")
w = bytearray(c.wram); w[0x31] = 0
for cur in (0, 1):
    o = bytearray(0x800); o[0x5C] = cur; co.run(0xC66A, o, 0, 0, 0, 0); m = title(w, cur=cur)[0]
    want = bytearray(co.ram[0x7E0:0x7EC]); want[0] -= 8; want[4] -= 8; want[8] -= 8      # the menu is one row higher
    if m[0x7E0:0x7EC] != want: fail("cursor", m[0x7E0:0x7EC].hex(), co.ram[0x7E0:0x7EC].hex())
seen = []
for k, lv in enumerate((3, None, 9)):
    if lv is not None: _, w = save(w, k, bytes([lv, 0x80, 0, 0, 0]))
w[0x31] = 0
for b in (0, 1, 0, 1, 0, 1, 0, 2, 0, 2, 0):
    m, w, t, s = title(w, new=b); seen.append((b, t, s))
print("\n".join("  %-5s %r sound %s" % ({0: "", 1: "right", 2: "left"}[b], t, ["%02X" % x for x in s]) for b, t, s in seen))
for args in (dict(new=0x10), dict(cd=1)):
    if title(w, **args)[2] is not None: fail("text left over for the next screen", args)
w[0x31] = 2; last = None
for i in range(125):
    m, w, t, s = title(w, held=0x20)
    if t != last or s: print("  Select held %3d: %r sound %s" % (i + 1, t, s)); last = t
if load(w, 2) != EMPTY or load(w, 0) == EMPTY: fail("erase")
# let go early: nothing happens
_, w = save(w, 1, progress()); w[0x31] = 1; w[0x33] = 0
for i in range(119): m, w, t, s = title(w, held=0x20)
m, w, t, s = title(w); 
if load(w, 1) == EMPTY or w[0x33] or not t.startswith("SLOT 2 LEVEL"): fail("let go early", t)
# power cut while erasing: the newest state or nothing, never the older one
a, b = progress(), progress(); _, w = save(w, 1, a); _, w = save(w, 1, b); w[0x31] = 1; w[0x33] = 119
for n in range(30):
    d = bytearray(w); r = bytearray(R.randbytes(0x800)); r[0x54] = 0; r[0x47] = 0x20; r[0x5E] = 6; c.wram = d; c.cut, c.n = n, 0
    try: c.run(L["callSave"], r, 0, (L["step"] - 1) & 255, 0, 0, bank=14); done = True
    except Cut: done = False
    g = load(c.wram, 1)
    if g not in ((EMPTY,) if done else (b, EMPTY)): fail("cut while erasing", n, g.hex())
    if done: break
print("erasing: ok, cut at %d places" % n)
# 6. password
_, w = save(w, 0, progress()); w[0x31] = 0; r = bytearray(R.randbytes(0x800)); r[0x5C] = 1; r[0x5E] = 6; r[0x4FC] = 0; c.wram = w; c.cut = None
c.run(L["callSave"], r, 0, (L["begin"] - 1) & 255, 0, 0, bank=14)
if c.ram[0x4FC]: fail("saving is on before the password is accepted")
r = play(b"\x65\x80\x00\x00\x00", 0); c.run(L["passAccepted"], r, 0, 0, 0, 0, bank=1)
if c.ram[0x4FC] != 0x80 or c.ram[0x48B] != 5: fail("passAccepted")
print("password: ok" if not bad else "", "\nPASS" if not bad else "\nFAIL %d" % bad); sys.exit(bool(bad))
