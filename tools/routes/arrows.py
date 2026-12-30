"""arrows.py <out folder> [write]: the arrow's directions for the whole world, packed into src/arrowdata.inc, with pictures (docs/ARROW.md).
Tables: 64 rooms, number of a pattern. Pattern: 4 x 4 parts of 64 x 60 pixels, 4 bits each: 0 up, clockwise to 7, 14 no way known, 15 no ground: the last direction stays"""
import sys, re; exec(open("tools/routes/fields.py").read().rsplit("if __name__",1)[0])
ALL={1,2,3,4,5}
def spot(S,c,r,x,y,h):                                     # a thing drops to the ground
    X,Y=at(c,r,x,y); g=grid(S,h)
    while not (g[Y+1][X]&3 or g[Y+1][X+1]&3 or g[Y+1][X] in (15,17,14)): Y+=1
    return X,Y
def land(S): return ST[S][0]*32+1,ST[S][1]*30+ST[S][3]//8   # there a jump leads to the ship ($9BD6, $9F7D)
def way(S,starts,goal,*have):                              # with what he has then; places that open later: with more
    r={}
    for s in starts:
        for h,m,q in have:
            for k,v in cells(field(S,s,h,m,q,goal)[1]).items():
                if r.get(k,14)==14: r[k]=v
    return r
def up(C,S):                                               # the place to jump
    c,r=ST[S][:2]
    for y in range(4):
        if C.get((c,r,0,y),15)<14: C[(c,r,0,y)]=0
    return C
K1,K12,K124,K1234,K5=({1},0,0),({1,2},0,1),({1,2,4},1,1),({1,2,3,4},1,1),(ALL,1,1)
def world():
    T=[]
    def t(name,S,C): T.append((name,S,C))
    I=lambda n:ITEM[0][n]
    t("Kazakh file 1",0,way(0,[0],I("file1"),K1)); t("Kazakh file 2",0,way(0,[0],I("file2"),K1)); t("Kazakh file 3",0,way(0,[0],I("file3"),K12)); t("Kazakh key 4",0,way(0,[0],I("key4"),({1,2},1,1)))
    t("Kazakh boss",0,way(0,[0],I("boss"),K1234)); t("Kazakh ship",0,ship())
    t("Egypt aqua boots",2,way(2,[2],spot(2,0,4,112,192,{1}),K1)); t("Egypt key 2",2,way(2,[2],spot(2,4,6,144,160,{1}),({1},0,1))); t("Egypt ship",2,up(way(2,[2],land(2),K1,({1},0,1),K5),2))
    t("Japan file 4",9,way(9,[9],spot(9,3,3,112,64,ALL),K12)); t("Japan ship",9,up(way(9,[9],land(9),K12),9))
    t("China magnet boots",3,way(3,[3],spot(3,7,0,112,100,{1,2}),K12)); t("China boss",3,way(3,[3],ITEM[3]["boss"],K124)); t("China ship",3,up(way(3,[3],land(3),K12,K124),3))
    B=way(4,[4],ITEM[4]["boss"],K1234); H=up(way(4,[4],land(4),K1234),4); M=way(4,[11],ITEM[4]["matic"],K5)      # Matic's part of the map is reached only through Australia
    for k,v in H.items():
        if M.get(k,14)==14: M[k]=v
    t("Africa boss",4,B); t("Africa Matic",4,M); t("Africa ship",4,H)
    t("Los Angeles exit",7,way(7,[7],ITEM[7]["exit"],K1234)); t("Los Angeles ship",7,up(way(7,[7],land(7),K1234),7)); t("Los Angeles key 5",8,way(8,[8],spot(8,3,1,128,160,ALL),K1234))
    t("Australia exit",10,way(10,[10],ITEM[10]["exit"],K5)); t("Australia ship",10,up(way(10,[10],land(10),K5),10))
    return T
def solid(S):                                              # parts where Strider can never be: anything may stand there
    g=grid(S,ALL); r=set()
    for R_ in range(8):
        for C_ in range(8):
            for y in range(4):
                for x in range(4):
                    Y0=R_*30+y*60//8; Y1=R_*30+((y+1)*60-1)//8
                    if not any(all(Y-j<0 or g[Y-j][X+i] not in (3,7,11,16) for j in range(3) for i in (0,1)) for Y in range(Y0,Y1+1) for X in range(max(0,C_*32+x*8-1),min(254,C_*32+x*8+8))): r.add((C_,R_,x,y))
    return r
GOAL=[0,1,4,7,9,255, 2,3,255, 5,255, 6,8,255, 10,12,255, 11,255, 255, 12,255]   # per table: number in goalList (goal5.s), 255 = every other goal
HOLES=[(13,0x9F90,0xA380),(13,0xA3C0,0xA500),(12,0xB640,0xB800),(8,0x8D50,0x8E90),(3,0xA25B,0xA300)]                      # places of the ROM nothing uses
def pack(tabs,stages,art,pats):                            # as src/unpack1.s describes
    o=[]; w=lambda v,n:o.extend((v>>i)&1 for i in range(n-1,-1,-1)); prev=None; S0=None
    for t,S in zip(tabs,stages):
        if S!=S0: S0=S; nxt=0
        last=0
        for r,i in enumerate(t):
            if prev and i==prev[r]: w(0,1)
            elif i==nxt: w(2,2)
            elif i==last: w(6,3)
            else: w(7,3); w(i,7)
            if i==nxt: nxt+=1
            last=i
        prev=t
    for v in art: w(v,8)
    for p in pats:
        for n in range(16):
            a=p[n-1] if n&3 else 15; b=p[n-4] if n>3 else 15; v=p[n]
            if v==a: w(0,1); continue
            w(1,1)
            if a!=b: w(v!=b,1)
            if a==b or v!=b: assert a<15 or v<8; w(a if v==15 else v,3)
    while len(o)%8: o.append(0)
    return bytes(int("".join(map(str,o[i:i+8])),2) for i in range(0,len(o),8))
def unpack(d,sets,npats):
    bit=(b>>i&1 for b in d for i in range(7,-1,-1)); g=lambda n:int("".join(str(next(bit)) for _ in range(n)),2); T=[]; prev=[0]*64
    for n in sets:
        nxt=0
        for _ in range(n):
            t=[]; last=0
            for r in range(64):
                v=prev[r] if not g(1) else nxt if not g(1) else last if not g(1) else g(7)
                if v==nxt: nxt+=1
                last=v; t.append(v)
            T.append(t); prev=t
    art=[g(8) for _ in range(192)]; P=[]
    for _ in range(npats):
        p=[]
        for n in range(16):
            a=p[n-1] if n&3 else 15; b=p[n-4] if n>3 else 15
            if not g(1): p.append(a); continue
            if a!=b and not g(1): p.append(b); continue
            v=g(3); p.append(15 if v==a else v)
        P.append(tuple(p))
    return T,art,P
def macro(name,rows): return ".macro "+name+"\n"+"".join("  "+r+"\n" for r in rows)+".endmacro\n"
def byts(v,n=16): v=list(v); return [".byte "+", ".join("$%02X"%x for x in v[i:i+n]) for i in range(0,len(v),n)]
if __name__=="__main__":
    T=world(); SOL={S:solid(S) for S in {t[1] for t in T}}; free=lambda p:tuple(p)
    want=[]                                                # per table and room 16 values, None = anything
    for n,S,C in T: want.append([tuple(C.get((c,r,x,y),None if (c,r,x,y) in SOL[S] else 15) for y in range(4) for x in range(4)) for r in range(8) for c in range(8)])
    fit=lambda a,b:all(x is None or y is None or x==y for x,y in zip(a,b)); join=lambda a,b:tuple(y if x is None else x for x,y in zip(a,b))
    tabs=[None]*len(T); sets={}                            # every stage has patterns of its own
    for S in dict.fromkeys(t[1] for t in T):
        K=[k for k,t in enumerate(T) if t[1]==S]; pats=[]
        for p in sorted({p for k in K for p in want[k]},key=lambda p:(sum(v is None for v in p),[99 if v is None else v for v in p])):
            for i,q in enumerate(pats):
                if fit(p,q): pats[i]=join(q,p); break
            else: pats.append(p)
        num=lambda p:next(i for i,q in enumerate(pats) if all(x is None or x==y for x,y in zip(p,q))); order=[]
        for k in K: tabs[k]=[num(p) for p in want[k]]; [order.append(i) for i in tabs[k] if i not in order]
        for k in K: tabs[k]=[order.index(i) for i in tabs[k]]
        sets[S]=[tuple(15 if v is None else v for v in pats[i]) for i in order]; assert len(sets[S])<=256
        for k in K:
            for p,i in zip(want[k],tabs[k]): assert all(x is None or x==y for x,y in zip(p,sets[S][i]))
    pats=sum(sets.values(),[]); bases={}; n=0
    for S,l in sets.items(): bases[S]=n; n+=len(l)
    pats=[tuple(15 if v==14 else v for v in p) for p in pats]                                                       # no way known: the last direction stays
    src=open("src/arrowdata.inc").read(); i=src.index(".macro ARROW_ART"); drawing=src[i:src.index(".endmacro",src.index(".macro ARROW_MAP"))+10]; art=[int(x,16) for x in re.findall(r"\$(\w\w)",drawing[:drawing.index(".endmacro")])]; assert len(art)==192
    stages=[t[1] for t in T]; packed=pack(tabs,stages,art,pats); nset=[stages.count(S) for S in sets]; assert unpack(packed,nset,len(pats))==(tabs,art,pats)
    TABS=0x6C00; ART=TABS+64*len(T); PATS=ART+192; END=PATS+8*len(pats); raw=bytes(sum(tabs,[]))+bytes(art)+bytes(p[i]<<4|p[i+1] for p in pats for i in range(0,16,2)); assert len(raw)==END-TABS and END<=0x7EFF,hex(END)
    pages=(END-TABS)//256; total=sum(raw[:256*pages])&0xFFFF; room=sum(e-s for _,s,e in HOLES); assert len(packed)<=room,(len(packed),room)
    if len(sys.argv)>2 and sys.argv[2]=="write":
        o="; made by tools/routes/arrows.py: the arrow's directions for every country, packed (src/unpack1.s)\n"
        for n,v in (("ARROW_TABS",TABS),("ARROW_ARTS",ART),("ARROW_PATS",PATS),("ARROW_END",END),("ARROW_WAYS",len(T)),("ARROW_PAGES",pages),("ARROW_SUM",total)): o+="%-11s = $%04X\n"%(n,v)
        i=0
        for k,(b,s,e) in enumerate(HOLES): o+=macro("ARROW_PACK%d"%k,byts(packed[i:i+e-s]) or ["; empty"]); i+=e-s
        o+=macro("ARROW_SETS",byts(nset)); o+=macro("ARROW_STAGES",byts(stages)); o+=macro("ARROW_GOALS",byts(GOAL))
        base=[PATS+8*bases.get(S,0) for S in range(11)]; o+=macro("ARROW_PATLO",byts(b&255 for b in base)); o+=macro("ARROW_PATHI",byts(b>>8 for b in base)); open("src/arrowdata.inc","w").write(o+drawing)
    for k,(n,S,C) in enumerate(T): print("%2d %-20s stage %2d rooms %2d parts %3d without a way %d"%(k,n,S,sum(any(v not in (None,15) for v in p) for p in want[k]),len(C),sum(v==14 for v in C.values())))
    print({S:len(l) for S,l in sets.items()}); print(len(T),"tables,",len(pats),"patterns,",len(raw),"bytes, packed",len(packed),"of",room)
    import pickle; pickle.dump((T,tabs,sets,bases,packed,pats,raw),open("build/routes/arrows.pkl","wb"))
