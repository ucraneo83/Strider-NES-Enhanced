"""routes.py: walls, platforms, pipes and ways of a stage. Run world.py (all ways) or fields.py (the arrow) from the project folder: sh tools/routes/run.sh world|fields <out folder>"""
import sys, collections, subprocess; O=sys.argv[1]; exec(open("tools/routes/stages.py").read().rsplit("if __name__",1)[0]); src=open("tools/places.py").read(); PL={}; exec(src[src.index("A=open"):src.rindex("if __name__")],PL)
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
    platforms(S,g)
    if S==10:                                              # Australia: the way leads over spikes (a jump and a little damage)
        for y in range(180,210):
            for x in range(64,96): g[y][x]=17 if g[y][x]==13 else g[y][x]
    return g
B14=lambda a:A[14*0x4000+a-0x8000]
def handler(S,k):                                          # the routine of an object kind (bank 14 $8000)
    i=B14(0x8123+S)+k; a=0x8018+2*i if i<0x80 else 0x811B+2*(i-0x80); return (B14(a)|B14(a+1)<<8)+1
def platforms(S,g):                                        # 17: carries like a ledge, over the whole way of the platform; 18: a lift, up and down
    def put(x0,x1,y,v=17):
        for x in range(max(0,x0//8),min(255,x1//8)+1):
            if 0<=y//8<240 and g[y//8][x] in (0,17): g[y//8][x]=v
    sg=lambda v:v-256 if v>127 else v
    for c,r,o in PL["objects"](S):
        h=handler(S,o[3]); x=c*256+o[1]; y=r*240+o[2]
        if h==0xB9EC: put(x-16,x+15,y)                      # falls 30 pictures after he steps on it
        elif h==0xB8C3:                                     # two that swing sideways
            for px,v in ((o[6]+o[7]*256,sg(o[4])),(o[5]+o[8]*256,sg(o[9]))): put(min(px,px+v*o[10])-16,max(px,px+v*o[10])+15,y)
        elif h==0xBB03:                                     # from wall to wall
            Y=y//8; a=b=x//8
            while a>0 and not g[Y][a-1]&3: a-=1
            while b<255 and not g[Y][b+1]&3: b+=1
            put(a*8,b*8+7,y)
        elif h==0xB76F:                                     # two that rise through the whole shaft
            for Y in range(1*240,7*240,8): put(x-16,x+15,Y,18)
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
        if r and r[0]!="stage": e.append(((q[0]>>4&7)*32+(q[1]>>4)*2,(q[0]&7)*30+(q[1]&15)*2,2 if q[0]&0x88 else i&1,r[0],r[1]+(3 if r[3]>0 else 0)))
    return e
def solve(S,held,queries,mag=0,aqua=0):
    g=grid(S,held); L=links(S); fn="build/routes/route.txt"
    with open(fn,"w") as f:
        f.write("256 240 %d %d\n"%(mag,aqua)+"\n".join(" ".join(map(str,r)) for r in g)+"\n%d\n"%(len(L))+"\n".join("%d %d %d %d %d"%l for l in L)+"\n"+"\n".join("%s %d %d %d %d"%q for q in queries)+"\n")
    out={}
    for l in subprocess.run(["build/routes/solve",fn],capture_output=True,text=True).stdout.splitlines():
        w=l.split(); out[w[0]]=[tuple(map(int,p.split(","))) for p in w[2:]] if w[1].isdigit() else None
    return g,L,out
def draw(g,L,ways,marks,K=3):
    im=Image.new("RGB",(256*K,240*K)); C={3:(84,110,170),1:(70,90,150),2:(70,90,150),15:(50,70,130),16:(200,60,200),7:(120,40,120),13:(160,60,20),17:(230,230,120),18:(150,150,80),8:(40,130,60),9:(40,160,70),10:(40,160,70),11:(40,160,70),14:(30,120,200),12:(30,60,120)}
    for y in range(240):
        for x in range(256):
            if g[y][x] in C: im.paste(C[g[y][x]],(x*K,y*K,x*K+K,y*K+K))
    d=ImageDraw.Draw(im); col=[(255,70,40),(255,190,40),(90,230,90),(90,220,255),(230,230,230),(255,120,200)]
    for a,b_,_k,c,e in L: d.line([(a*K,b_*K),(c*K,e*K)],fill=(0,160,160))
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
