import sys, subprocess, collections; O=sys.argv[1]; exec(open("tools/routes/world.py").read().split("T=[(")[0])
def field(S,s,held,mag,aqua,goal):
    g=grid(S,held); L=links(S); a=cellof(ST[s]); fn="build/routes/field.txt"
    with open(fn,"w") as f: f.write("256 240 %d %d\n"%(mag,aqua)+"\n".join(" ".join(map(str,r)) for r in g)+"\n%d\n"%(len(L))+"\n".join("%d %d %d %d %d"%l for l in L)+"\ng %d %d %d %d\n"%(*a,*goal))
    out=subprocess.run(["build/routes/field",fn],capture_output=True,text=True).stdout.split("\n"); assert "FIELD" in out[0],out[0]
    return g,{(int(x),int(y)):(int(d),int(v)) for x,y,d,v in reversed([l.split() for l in out[1:] if l.count(" ")==3])}   # ground wins over air
def cells(F_):                                             # parts without ground: how to steer while falling (32 + direction)
    F={k:q for k,q in F_.items() if q[1]<32}; r=cells0(F); a={}
    for (x,y),(d,v) in F_.items():
        if v>=32: by=max(0,y*8-4); a.setdefault(((x>>5),(by//240),(x&31)>>3,(by%240)//60),collections.Counter())[v&15]+=1
    for k,c in a.items():
        if k not in r and sum(c.values())>=6: r[k]=c.most_common(1)[0][0]
    return r
def cells0(F):                                              # 64 x 60 px parts: the direction most of its ground wants; none: 15
    r={}
    for (x,y),(d,v) in F.items():
        by=max(0,y*8-1); r.setdefault(((x>>5),(by//240),(x&31)>>3,(by%240)//60),collections.Counter())[v&15]+=12 if v>15 else 1                 # beside a passage on the way: up or down
    for c in r.values():                                   # 14: no way known from here, only when the part has nothing else
        if len(c)>1: c.pop(14,None)
    return {k:c.most_common(1)[0][0] for k,c in r.items()}
def fall(n):                                              # a file or key drops to the ground when it appears
    x,y=ITEM[0][n]; g=grid(0,set())
    while not (g[y+1][x]&3 or g[y+1][x+1]&3 or g[y+1][x]==15): y+=1
    return x,y
for n in ("file1","file2","file3","key4"): o=ITEM[0][n]; ITEM[0][n]=fall(n); print(n,o,"on the ground at",ITEM[0][n])
GOALS=[("file1",{1},0,0),("file2",{1},0,0),("file3",{1,2},0,1),("key4",{1,2},1,1),("boss",{1,2,3,4},1,1)]
SHIP=(1,108)                                              # on the beam (113; the solver accepts 106 to 113): room 0,3, x below 32: a jump there leads to the Blue Dragon ($9BD6, $9F7D)
def ship():                                               # the way back with what one has at that time; places that only later keys open: with those
    r={}
    for h,m,q in (({1},0,0),({1,2},0,1),({1,2},1,1),({1,2,3,4},1,1)):
        F_=field(0,0,h,m,q,SHIP)[1]; c=cells(F_)
        for k,v in c.items():
            if r.get(k,14)==14: r[k]=v
    for y in range(4):
        if (0,3,0,y) in r: r[(0,3,0,y)]=0                 # up: jump
    return r
def inc(pats,tabs):                                       # the directions into src/arrowdata.inc; the drawing in it stays
    f="src/arrowdata.inc"; t=open(f).read(); nib=[[p[i]<<4|p[i+1] for i in range(0,16,2)] for p in pats]
    def rows(v): return "".join("  .byte "+", ".join("$%02X"%x for x in v[i:i+16])+"\n" for i in range(0,len(v),16))
    def put(t,name,body):
        i=t.index(".macro "+name)+len(".macro "+name)+1; j=t.index(".endmacro",i); return t[:i]+body+t[j:]
    old=t; print("old:",{n:t[t.index(".macro "+n):t.index(".endmacro",t.index(".macro "+n))].count("$") for n in ("ARROW_PATTERNS","ARROW_TABLES","ARROW_SHIP")})
    if len(sys.argv)>2 and sys.argv[2]=="write":
        t=put(t,"ARROW_PATTERNS",rows(sum(nib,[]))); t=put(t,"ARROW_TABLES",rows(sum(tabs[:5],[]))); t=put(t,"ARROW_SHIP",rows(tabs[5])); open(f,"w").write(t)
    return nib
if __name__=="__main__":
    pats=[]; tabs=[]; ims=[]
    for n,h,m,q in GOALS+[("ship",{1,2,3,4},1,1)]:
        if n=="ship": g=grid(0,h); C=ship(); ITEM[0][n]=SHIP; t=[]
        else: g,F_=field(0,0,h,m,q,ITEM[0][n]); C=cells(F_); t=[]
        for r in range(8):
            for c in range(8):
                p=tuple(C.get((c,r,x,y),15) for y in range(4) for x in range(4))
                f=[v for v in p if v!=15]
                if f: p=tuple(v if v!=15 else 15 for v in p)
                if p not in pats: pats.append(p)
                t.append(pats.index(p))
        tabs.append(t); im=draw(g,[],{},{n:ITEM[0][n]},3); d=ImageDraw.Draw(im); V=[(0,-1),(1,-1),(1,0),(1,1),(0,1),(-1,1),(-1,0),(-1,-1)]
        for (c,r,x,y),v in C.items():
            if v>7:
                if v==14: X,Y=(c*32+x*8+4)*3,int((r*30+y*7.5+3.75)*3); d.line([(X-5,Y-5),(X+5,Y+5)],fill=(255,60,60),width=2); d.line([(X-5,Y+5),(X+5,Y-5)],fill=(255,60,60),width=2)
                continue
            X,Y=(c*32+x*8+4)*3,int((r*30+y*7.5+3.75)*3); a,b=V[v]; l=8 if a and b else 10; d.line([(X-a*l,Y-b*l),(X+a*l,Y+b*l)],fill=(255,220,60),width=2); d.ellipse([X+a*l-3,Y+b*l-3,X+a*l+3,Y+b*l+3],fill=(255,80,40))
        ims.append(im); print(n,"parts",len(C),"rooms used",sum(any(v!=15 for v in pats[i]) for i in t),"patterns so far",len(pats))
    print("bytes: tables",64*len(tabs),"patterns",8*len(pats)); s=Image.new("RGB",(768*3,720*2)); [s.paste(i,((k%3)*768,(k//3)*720)) for k,i in enumerate(ims)]; s.save(O+"/fields.png"); inc(pats,tabs)
