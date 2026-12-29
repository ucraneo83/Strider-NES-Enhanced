"""ribbon.py <letters.txt> <out.inc>: the ENHANCED ribbon of the title screen, our own drawing in the style of the Ultimate projects: dark,
black at the ends and blue in the middle, thin white edge, white capitals with a black shadow. 96 x 16 dots, 24 tiles."""
import sys
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
def letters(f):
    d, k = {}, None
    for l in open(f):
        l = l.rstrip("\n")
        if l.startswith(";") or not l: continue
        if len(l) == 1: k = l; d[k] = []
        else: d[k].append(l)
    return d
def ribbon(W, H, font, pitch):                       # 0 black, 1 white, 2 light blue, 3 dark blue
    L = letters(font); h = len(L["E"]); w = len(L["E"][0]); g = [[0] * W for _ in range(H)]
    for y in range(H):
        for x in range(W):
            edge = min(x, W - 1 - x) / (W / 2); light = max(0, min(1, (edge - .12) / .55)); g[y][x] = 3 if light * 16 > BAYER[y & 3][x & 3] + .5 else 0
    for x in range(W): g[0][x] = g[H - 1][x] = 1
    tot = pitch * 7 + w; x0 = (W - tot + 1) // 2; y0 = (H - h) // 2; pts = [(x0 + i * pitch + c, y0 + r) for i, ch in enumerate("ENHANCED") for r, l in enumerate(L[ch]) for c, v in enumerate(l) if v == "#"]
    for x, y in pts:
        if 0 < y + 1 < H - 1 and x + 1 < W: g[y + 1][x + 1] = 0
    for x, y in pts: g[y][x] = 1
    return g
if __name__ == "__main__":
    g = ribbon(96, 16, sys.argv[1], 11)
    with open(sys.argv[2], "w") as f:
        for ty in range(2):
            for tx in range(12):
                r = [g[ty * 8 + y][tx * 8:tx * 8 + 8] for y in range(8)]
                f.write("  .byte " + ", ".join("$%02X" % sum((v >> p & 1) << 7 - x for x, v in enumerate(l)) for p in (0, 1) for l in r) + "\n")
