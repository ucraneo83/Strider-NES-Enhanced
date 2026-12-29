"""prof_sum.py <top> <run> ...: hottest stretches of code over several prof.lua runs"""
import sys
D={}; n=0
for g in sys.argv[2:]:
    L=open("build/t/%s/prof.txt"%g).read().split("\n"); n+=int(L[0].split()[0])
    for l in L[1:]:
        if l: b,a,c=l.split(); k=(int(b),int(a,16)); D[k]=D.get(k,0)+int(c)
runs=[]
for k in sorted(D):
    if runs and runs[-1][0]==k[0] and 0<k[1]-runs[-1][2]<=8: runs[-1][2]=k[1]; runs[-1][3]+=D[k]
    else: runs.append([k[0],k[1],k[1],D[k]])
print("cycles per frame, %d frames"%n)
for r in sorted(runs,key=lambda r:-r[3])[:int(sys.argv[1])]: print("b%-2d %04X-%04X %6d"%(r[0],r[1],r[2],r[3]/n))
