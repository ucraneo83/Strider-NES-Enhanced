import sys, collections, subprocess; O=sys.argv[1]; exec(open(O+"/scripts/stages.py").read().rsplit("if __name__",1)[0]); src=open("tools/places.py").read(); PL={}; exec(src[src.index("A=open"):src.rindex("if __name__")],PL)
ALT={0:(0x801A,0x808A,lambda c,r:r<3 or (c>=6 and r<6)),2:(0x9B5A,0,None),3:(0x801A,0,None),4:(0x933A,0x92CA,lambda c,r:r<3 and c<6),7:(0xA88A,0,None),8:(0xA01A,0,None),9:(0xA08A,0,None),10:(0xA0FA,0,None),6:(0x801A,0,None),1:(0x9BCA,0,None)}
def grid(S,held):
    b,mp,blk,scr=stage(S); r0,r1,rule=ALT[S]; t0=types(b,r0); t1=types(b,r1) if r1 else t0; Rd=globals()["R"]; g=[[0]*256 for _ in range(240)]
    for y in range(240):
        for x in range(256):
            c,r=x>>5,y//30; t=t1 if rule and rule(c,r) else t0; X,Y=x&31,y%30; sc=Rd(b,mp+r*8+c); bl=Rd(b,(scr+sc*64+(Y>>2)*8+(X>>2))&0xFFFF); m=Rd(b,(blk+bl*5+((Y>>1)&1)*2+((X>>1)&1))&0xFFFF); v=F(0xDE85+((t[m&63]*2)&0xFF)+(Y&1)); g[y][x]=(v&15) if x&1 else v>>4
    for c,r,o in PL["objects"](S):
        if o[3]==0x0F and S in (0,2,3) and (o[12]&7) not in held|{0}:
            for i in (0,1):
                X=c*32+o[1]//8+i-1; Y=r*30+o[2]//8-1
                for _ in range(22):
                    if Y<0 or g[Y][X] in (3,11): break
                    g[Y][X]=16; Y-=1
    return g
def pt(q): return ((q[0]>>4&7)*32+(q[1]>>4)*2+1, (q[0]&7)*30+(q[1]&15)*2-1)      # the middle: a passage is 32 px wide
def links(S,g=None,tell=None):                             # one line per entrance: from, to. The first of a pair is entered with Down, the second by jumping into it, bit 3 of the room: sideways ($9D73)
    g=g or grid(S,set()); Q=list(PL["exits"](S)); e=[]; inside=lambda X,Y:0<=X<255 and 0<=Y<240 and g[Y][X]&3
    way=lambda i:((-1 if i&1 else 1,0) if Q[i][0]&8 else (0,-1 if i&1 else 1))
    def fly(i):                                                         # through one pipe to its end ($8598); None: no pipe
        x,y=pt(Q[i]); dx,dy=way(i); n=0
        while not inside(x,y) and n<14: x+=dx; y+=dy; n+=1
        if not inside(x,y): return None
        while inside(x,y): x+=dx; y+=dy
        return (x,y,dx,dy) if 0<=x<255 and 0<=y<240 else None
    for i,q in enumerate(Q):
        if not (q[0] or q[1]): continue                                 # no entrance here
        if q[0]&0x88==0x88: continue                                    # another stage
        r=fly(i); used=[i]
        while r and len(used)<12:                                       # at the end another entrance that takes Strider by itself (bit 7 or 3)?
            n=[k for k,p in enumerate(Q) if k not in used and p[0]&0x88 and abs(pt(p)[0]-r[0])<=2 and abs(pt(p)[1]-r[1])<=3]
            if not n: break
            used.append(n[0])
            if Q[n[0]][0]&0x88==0x88: r=("stage",); break
            r=fly(n[0]) or r
        if tell: print("stage",S,"%02X%02X"%tuple(q[:2]),"by itself" if q[0]&0x88 else "",pt(q),"->",r[:2] if r else "nothing","through "+" ".join("%02X%02X"%tuple(Q[k][:2]) for k in used[1:]) if len(used)>1 else "")
        if r and r[0]!="stage": e.append((*pt(q),r[0],r[1]+(3 if r[3]>0 else 0)))
    return e
def solve(S,held,queries,mag=0,aqua=0):
    g=grid(S,held); L=links(S); fn="/tmp/route.txt"
    with open(fn,"w") as f:
        f.write("256 240 %d %d\n"%(mag,aqua)+"\n".join(" ".join(map(str,r)) for r in g)+"\n%d\n"%(len(L))+"\n".join("%d %d %d %d"%l for l in L)+"\n"+"\n".join("%s %d %d %d %d"%q for q in queries)+"\n")
    out={}
    for l in subprocess.run(["/tmp/solve",fn],capture_output=True,text=True).stdout.splitlines():
        w=l.split(); out[w[0]]=[tuple(map(int,p.split(","))) for p in w[2:]] if w[1].isdigit() else None
    return g,L,out
def draw(g,L,ways,marks,K=3):
    im=Image.new("RGB",(256*K,240*K)); C={3:(84,110,170),1:(70,90,150),2:(70,90,150),15:(50,70,130),16:(200,60,200),7:(120,40,120),13:(160,60,20),8:(40,130,60),9:(40,160,70),10:(40,160,70),11:(40,160,70),14:(30,120,200),12:(30,60,120)}
    for y in range(240):
        for x in range(256):
            if g[y][x] in C: im.paste(C[g[y][x]],(x*K,y*K,x*K+K,y*K+K))
    d=ImageDraw.Draw(im); col=[(255,70,40),(255,190,40),(90,230,90),(90,220,255),(230,230,230),(255,120,200)]
    for a,b_,c,e in L: d.line([(a*K,b_*K),(c*K,e*K)],fill=(0,160,160))
    for i,(n,w) in enumerate(ways.items()):
        for x,y in w or []: d.rectangle([x*K+1+i%3,y*K-2,x*K+3+i%3,y*K],fill=col[i%6])
    for n,(x,y) in marks.items(): d.ellipse([x*K-6,y*K-6,x*K+8,y*K+8],outline=(255,255,255),width=2); d.text((x*K+10,y*K-6),n,fill=(255,255,255))
    return im
def rooms(w):
    r=[]
    for x,y in w:
        q=(x>>5,y//30)
        if not r or r[-1]!=q: r.append(q)
    return " > ".join("%d,%d"%q for q in r)
if __name__=="__main__":
    at=lambda c,r,x,y:(c*32+x//8,r*30+y//8); st=at(0,3,128,191)
    G1={"file1":at(4,3,176,96),"file2":at(1,2,192,64)}; G2={"file3":at(1,1,112,64),"key4":at(5,0,208,96)}; G3={"boss?77":at(7,7,192,170),"room4,5":at(5,5,40,190)}
    g,L,w1=solve(0,{1},[(n,*st,*p) for n,p in G1.items()]); _,_,w2=solve(0,{1,2},[(n,*st,*p) for n,p in G2.items()]); _,_,w3=solve(0,{1,2,3,4},[(n,*st,*p) for n,p in G3.items()])
    W_={**w1,**w2,**w3}
    for n,w in W_.items(): print(n, "NOT REACHED" if not w else "%d cells: %s"%(len(w),rooms(w)))
    draw(g,L,W_,{**G1,**G2,**G3,"START":st}).save(O+"/art/k1.png")
