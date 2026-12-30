"""live.py: after every call of the tile look-up in the original, follow all paths (into calls, and back out to every caller) until $00, $01, $02
are written. Prints each place that could read one of them first: there the leftover of the look-up would matter."""
import sys
src = open("test/equal.py").read(); ns = {"__name__": "x"}; exec(compile(src[:src.index("old, new = (Cpu")], "equal.py", "exec"), ns); OPS = ns["OPS"]
A = open("rom/strider.nes", "rb").read()[16:]
SW = (1, 3, 14)                                             # switchable banks with object code
DRAW = len(sys.argv) > 1 and sys.argv[1] == "draw"
LOOK = {0xEEE4} if DRAW else {0xC8E9, 0xC904, 0xDFB8, 0xDF1E}
BYTES = (0x01, 0x0A, 0x0B, 0x0C, 0x0D, 0x0E, 0x10) if DRAW else (0, 1, 2); FULL = (1 << len(BYTES)) - 1
def rd(b, a): return A[(15 if a >= 0xC000 else b) * 0x4000 + (a & 0x3FFF)]
def ins(b, a):
    if a < 0x8000 or a > 0xFFFC: return None
    op = rd(b, a)
    if op not in OPS: return None
    n, m = OPS[op]; l = 1 if m in ("imp", "acc") else 3 if m in ("abs", "abx", "aby") else 2
    return n, m, l, (rd(b, a+1) | rd(b, a+2) << 8) if l == 3 else rd(b, a+1) if l == 2 else None
def nxt(b, a):                                              # successors inside a routine, calls stepped over
    i = ins(b, a)
    if not i: return None
    n, m, l, v = i
    if n == "rts": return []
    if n == "jmp": return [(b, v)]
    if m == "rel": return [(b, a+2), (b, a+2+(v ^ 128)-128)]
    return [(b, a+l)]
# routines: every JSR target, with the RTSs it can reach
def flood(b, a):
    seen, st, r = set(), [(b, a)], set()
    while st:
        k = st.pop()
        if k in seen: continue
        seen.add(k); s = nxt(*k)
        if s is None: continue
        if not s: r.add(k)
        st += s
    return r
calls = {}
for b in SW + (15,):
    base = 0xC000 if b == 15 else 0x8000
    for i in range(0x3FFD):
        if A[b*0x4000+i] == 0x20:
            t = A[b*0x4000+i+1] | A[b*0x4000+i+2] << 8
            if t >= 0xC000: calls.setdefault((None, t), []).append((b, base+i))
            elif t >= 0x8000:
                for q in (SW if b == 15 else (b,)): calls.setdefault((q, t), []).append((b, base+i))
owner = {}
for (q, t), sites in calls.items():
    for q2 in ((q,) if q else SW):
        for k in flood(q2, t): owner.setdefault((k if k[1] < 0xC000 else (None, k[1])), set()).add((q, t))
hits = {}; seen = set(); st = []
for t in LOOK:
    for b, a in calls.get((None, t), []): 
        if t in (0xDFB8,) and b == 15 and 0xDF00 <= a < 0xDFB8: pass
        for q in ((b,) if b != 15 else SW): st.append(((q, a+3), FULL, (), ((b, a),)))
unk = set()
while st:
    k, live, stack, way = st.pop()
    if (k, live, stack) in seen: continue
    seen.add((k, live, stack)); i = ins(*k)
    if not i: unk.add(k); continue
    n, m, l, v = i; b, a = k
    def r(z):
        global live
        if live >> z & 1: hits.setdefault("%d:%04X %s $%02X%s" % (15 if a >= 0xC000 else b, a, n, v, m), {}).setdefault(z, way)
    if m == "zp" and v in BYTES:
        if n in ("sta", "stx", "sty"): live &= ~(1 << BYTES.index(v))
        else: r(BYTES.index(v))
    elif m == "izy" and (v in BYTES or v + 1 in BYTES):
        for z in (v, v+1):
            if z in BYTES: r(BYTES.index(z))
    elif m == "zpx" and v in BYTES: hits.setdefault("%d:%04X %s $%02X,x" % (15 if a >= 0xC000 else b, a, n, v), {}).setdefault(9, way)
    if not live: continue
    if n == "jsr":
        if v in LOOK: continue                              # overwritten by the next look-up, as in the original
        st.append(((b, v), live, stack + ((b, a+3),), way + ((b, a),))) if len(stack) < 7 else unk.add(k); continue                 # its RTS comes back through owner
    if n == "rts" and stack: st.append((stack[-1], live, stack[:-1], way)); continue
    if n == "rts":
        for q, t in owner.get(k if a < 0xC000 else (None, a), ()):
            for cb, ca in calls[(q, t)]:
                for q2 in ((cb,) if cb != 15 else (b,)): st.append(((q2, ca+3), live, (), way + ((b, a), (cb, ca))))
        continue
    for s in nxt(b, a): st.append((s, live, stack, way))
print(len(seen), "states,", len(unk), "ends in bytes that are not code")
for h in sorted(hits): print("  read first:", h, "bytes", ["%02X" % BYTES[z] if z < 9 and z < len(BYTES) else z for z in sorted(hits[h])], "by way of", " ".join("%d:%04X" % (15 if a >= 0xC000 else b, a) for b, a in min(hits[h].values(), key=len)))
