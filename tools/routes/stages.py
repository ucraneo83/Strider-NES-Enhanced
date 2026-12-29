import sys
from PIL import Image, ImageDraw
out=sys.argv[1]
A=open("rom/strider.nes","rb").read()[16:]
F=lambda a:A[0x3C000+a-0xC000]; W=lambda a:F(a)|F(a+1)<<8
def R(b,a): return A[(15 if a>=0xC000 else b)*0x4000+(a&0x3FFF)]
def w(b,a): return R(b,a)|R(b,a+1)<<8
def types(b,rec):
    g=[R(b,rec+i) for i in range(64)]; t=[]
    base=w(4,0x8004)
    for i in range(64):
        n=R(b,rec+64+i//2)<<(4*(i%2))&0xFF; c=(n>>4)&3
        t.append(R(4,base+c*256+g[i])+(16 if n&0x80 else 0))
    return t
def stage(s):
    b=(F(0xCE19+s)+8)&15; e=0xCD41+8*(s+1); mp,blk,scr=(w(b,W(e+i)) for i in (0,2,4)); return b,mp,blk,scr
def render(s,rec,k=2,rows=9):
    b,mp,blk,scr=stage(s); t=types(b,rec); im=Image.new("RGB",(8*32*k,rows*30*k)); px=im.load()
    for r in range(rows):
        for c in range(8):
            sc=R(b,mp+r*8+c)
            for y in range(30):
                for x in range(32):
                    bl=R(b,(scr+sc*64+(y>>2)*8+(x>>2))&0xFFFF); m=R(b,(blk+bl*5+((y>>1)&1)*2+((x>>1)&1))&0xFFFF)
                    v=F(0xDE85+((t[m&63]*2)&0xFF)+(y&1)); v=(v&15) if x&1 else v>>4
                    col={0:(20,20,40),3:(170,170,185),1:(60,200,90),2:(200,200,60),7:(255,0,255),15:(90,140,255),9:(0,220,220),13:(255,120,0),12:(255,60,60)}.get(v,(160,80,200))
                    for q in range(k*k): px[(c*32+x)*k+q%k,(r*30+y)*k+q//k]=col
    d=ImageDraw.Draw(im)
    for c in range(9): d.line([(c*32*k,0),(c*32*k,im.height)],fill=(110,0,0))
    for r in range(rows+1): d.line([(0,r*30*k),(im.width,r*30*k)],fill=(110,0,0))
    return im
if __name__=="__main__":
    k=1
    for s in (0,1,3,4,5,8):
        recs=[]
        for i in [None]+list(range(6)):
            p=W(0xCD41+8*(s+1)+6) if i is None else W(0xCDB9+12*s+2*i)
            if p&0xFF!=0xFF and p not in recs: recs.append(p)
        ims=[render(s,p,1) for p in recs]; sh=Image.new("RGB",(sum(i.width+8 for i in ims),ims[0].height+12)); d=ImageDraw.Draw(sh); x=0
        for i,p in zip(ims,recs): sh.paste(i,(x,12)); d.text((x,0),"stage %d set %04X"%(s,p),fill=(255,255,255)); x+=i.width+8
        sh.save(f"{out}/st{s}.png"); print(s,sh.size,["%04X"%p for p in recs])
