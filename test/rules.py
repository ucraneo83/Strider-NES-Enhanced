"""rules.py <look.txt> ...: how often would a memory of 16 cells have the answer, with different rules for the place? And what would a perfect one reach?"""
import sys
runs = []
for p in sys.argv[1:]:
    seq = []
    for l in open(p):
        for w in l.split():
            if w == "F": seq.append(None)
            else: a, b, c, d = (int(x, 16) for x in w.split(".")); seq.append((a, b, c, d))
        seq.append("|")
    runs.append((p.split("/")[-2], seq))
def rate(seq, f, n=16):
    mem = [None]*n; miss = tot = 0
    for k in seq:
        if k == "|": continue
        if k is None: mem = [None]*n; continue
        tot += 1
        if k[0] > 15 or k[1] > 7: miss += 1; continue
        s = f(*k)
        if mem[s] != k: miss += 1; mem[s] = k
    return miss, tot
def lru(seq, n=16):
    mem = []; miss = tot = 0
    for k in seq:
        if k == "|": continue
        if k is None: mem = []; continue
        tot += 1
        if k[0] > 15 or k[1] > 7: miss += 1; continue
        if k in mem: mem.remove(k)
        else: miss += 1; mem = mem[-(n-1):]
        mem.append(k)
    return miss, tot
R = {"now: (line*4) xor pixel": lambda r, c, l, p: (l*4 ^ p) & 15, "line*4 + pixel": lambda r, c, l, p: (l*4 + p) & 15, "line xor pixel": lambda r, c, l, p: (l ^ p) & 15}
for a in range(1, 16):
    for b in (1, 3, 5, 7, 9, 11, 13): R["line*%d + pixel*%d" % (a, b)] = lambda r, c, l, p, a=a, b=b: (l*a + p*b) & 15
for nm, seq in runs:
    steps = seq.count("|"); out = sorted((rate(seq, f)[0], k) for k, f in R.items()); m, t = rate(seq, R["now: (line*4) xor pixel"])
    print("%s: %d steps, %.1f look-ups a step; now %.2f missing a step (%.0f in 100); best rule %s: %.2f; line*4+pixel %.2f; 16 cells kept perfectly (oldest out) %.2f; 32 cells %.2f" % (nm, steps, t/steps, m/steps, 100*m/t, out[0][1], out[0][0]/steps, rate(seq, R["line*4 + pixel"])[0]/steps, lru(seq)[0]/steps, lru(seq, 32)[0]/steps))
tot = {k: sum(rate(s, f)[0] for _, s in runs) for k, f in R.items()}; print("all runs together:", ", ".join("%s %d" % (k, v) for v, k in sorted((v, k) for k, v in tot.items())[:6]), "| now", tot["now: (line*4) xor pixel"])
