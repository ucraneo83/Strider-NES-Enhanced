"""sheet.py <run dir> <out png> [columns]: contact sheet of a run's screenshots"""
import sys, glob, os
from PIL import Image, ImageDraw
f = sorted(glob.glob(sys.argv[1] + "/*.png")); c = int(sys.argv[3]) if len(sys.argv) > 3 else 5
im = [Image.open(x).convert("RGB") for x in f]; w, h = im[0].size
s = Image.new("RGB", (w*c, h*((len(im)+c-1)//c)))
for i, m in enumerate(im):
    ImageDraw.Draw(m).text((2, 2), os.path.basename(f[i])[:-4], fill=(255,255,0)); s.paste(m, (i%c*w, i//c*h))
s.save(sys.argv[2])
