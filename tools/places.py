"""places.py: files, keys, boots, doors and passages of every stage, from the original ROM (rom/strider.nes): object lists bank 3 $8000,
passages bank 1 $9F51. Record: number, x, y, kind, item bit, ... For the arrow to the next goal."""
A=open("rom/strider.nes","rb").read()[16:]; B=lambda a:A[3*0x4000+a-0x8000]; W=lambda a:B(a)|B(a+1)<<8; T=lambda a:A[0x4000+a-0x8000]
NAME={0:"Kazakh",1:"Egypt out",2:"Egypt in",3:"China",4:"Africa",7:"Los Angeles",8:"Red Dragon",9:"Japan",10:"Australia"}
allp=sorted({W(W(0x8000+2*s)+2*k) for s in range(12) for k in range(64)}); nxt=dict(zip(allp,allp[1:]+[allp[-1]+13])); BIT={0x80:1,0x40:2,0x20:3,0x10:4,8:5,4:6}
def objects(s):
    t=W(0x8000+2*s)
    for k in range(64):
        p=W(t+2*k)
        for q in range(p,nxt[p]-12,13):
            o=[B(q+i) for i in range(13)]
            if o[1]!=0xFF: yield k&7,k>>3,o
def exits(s):
    p=T(0x9F51+2*s)|T(0x9F52+2*s)<<8; y=0; r=[]
    while T(p+y)!=0xFF and y<200: r.append((T(p+y),T(p+y+1))); y+=2
    return r
if __name__=="__main__":
    import collections
    for s,n in NAME.items():
        kinds=collections.Counter(); print("==",s,n)
        for c,r,o in objects(s):
            kinds["%02X"%o[3]]+=1; t={(0x57,2):"file",(0x58,1):"key",(0x59,0):"boots"}.get((o[6],o[7]))
            if t: print("  %d,%d at %3d,%3d  %s %s"%(c,r,o[1],o[2],t,BIT.get(o[4])))
            if o[3] in (0x0F,1): print("  %d,%d at %3d,%3d  door kind %02X key %d   %s"%(c,r,o[1],o[2],o[3],o[12]&7," ".join("%02X"%x for x in o)))
        e=exits(s); print("  passages:", "; ".join("%d,%d at %d,%d -> %d,%d at %d,%d%s"%(a[0]>>4&7,a[0]&7,(a[1]>>4)*16,(a[1]&15)*16,b[0]>>4&7,b[0]&7,(b[1]>>4)*16,(b[1]&15)*16," [%02X %02X]"%(a[0]&0x88,b[0]&0x88) if (a[0]|b[0])&0x88 else "") for a,b in zip(e[::2],e[1::2]) if a[0]|b[0]))
        print("  kinds:",dict(kinds.most_common(14)))
