"""lock.py <run a> <run b>: how long do two lock.lua runs stay identical, and where was the first dropped frame?"""
import sys
a,b=(open("build/t/%s/lock.txt"%v).read().split("\n")[:-1] for v in sys.argv[1:3])
def drops(x): return [i for i,(p,q) in enumerate(zip(x,x[1:])) if ((int(q[:2],16)-int(p[:2],16))&255)>1]
n=0
while n<min(len(a),len(b)) and a[n][3:]==b[n][3:]: n+=1
print("game frames %d and %d; identical for the first %d"%(len(a),len(b),n))
print("dropped at: a",drops(a)[:8],"b",drops(b)[:8])
if n<min(len(a),len(b)): print(" ",a[n]); print(" ",b[n])
