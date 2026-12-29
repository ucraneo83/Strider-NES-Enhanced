import sys, re
from PIL import Image, ImageDraw
d, out = sys.argv[1:3]; rows = {}
L = [l for l in open(d+"/log.txt") if " counter " in l]
im = []
for i, l in enumerate(L):
    m = re.match(r"(\w+) f(\d+) counter (\d+) point (\S+) player (\d+),(\d+)", l); n, f, c, p, x, y = m.groups()
    # the picture of a game frame is shown one frame later
    nx = "%s/%s%02d.png" % (d, n, min(int(f)+1, 13)); s = Image.open(nx).convert("RGB").crop((int(x)-30, int(y)-70, int(x)+50, int(y)+12)).resize((240, 246), 0)
    g = ImageDraw.Draw(s); g.text((3, 3), "%s %s c%s" % (n, f, c), fill=(255,255,0)); g.line([(0, 213), (240, 213)], fill=(0,120,0))
    if p != "-":
        a, b = map(int, p.split(",")); a, b = (a-int(x)+30)*3, (b-int(y)+70)*3; g.ellipse([a-6, b-6, a+6, b+6], outline=(255,0,0), width=3)
    im.append(s)
S = Image.new("RGB", (240*7, 246*6))
for i, s in enumerate(im): S.paste(s, (i % 7 * 240, i // 7 * 246))
S.save(out)
