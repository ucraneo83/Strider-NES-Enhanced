"""prof.py <prof.txt> [top]: cycles per frame by routine (a routine starts at a JSR/JMP target seen in the ROM)"""
import sys, bisect, collections
L = open(sys.argv[1]).read().split("\n"); n = int(L[0].split()[0])
D = [(int(b), int(a, 16), int(c)) for b, a, c in (l.split() for l in L[1:] if l)]
rom = open("rom/strider.nes", "rb").read()[16:]
T = collections.defaultdict(set)
hit = {(b, a) for b, a, c in D}
for b, a, c in D:
    o = (15 if a >= 0xC000 else b) * 0x4000 + (a & 0x3FFF)
    if rom[o] == 0x20:
        t = rom[o+1] | rom[o+2] << 8
        T[0 if t >= 0xC000 else b].add(t)
for k in T: T[k].add(0x8000 if k else 0xC000)
T[0].update((0xC161, 0xC167))   # the idle loop on its own
T = {k: sorted(v) for k, v in T.items()}
R = collections.Counter(); tot = sum(c for _, _, c in D)
for b, a, c in D:
    k = 0 if a >= 0xC000 else b
    s = T.get(k, [0]); i = bisect.bisect_right(s, a) - 1
    R[(k, s[i])] += c
print("total %d cycles per frame" % (tot / n))
for (b, a), c in R.most_common(int(sys.argv[2]) if len(sys.argv) > 2 else 25):
    print("%s $%04X %6d  %4.1f%%" % ("fixed  " if a >= 0xC000 else "bank %2d" % b, a, c / n, 100 * c / tot))
