# makes src/arrowdata.inc from the directions of fields.py and the drawing in arrow.py (written for one working folder)
S="./"  # your working folder
src=open(S+"scripts/arr1.py").read()
a=src.index("art=tile(up,0,0)"); b=src.index("open(\"src/arrowdata.inc\""); 
new='''full=lambda m:tile(m,0,0)+tile(m,1,0)+tile(m,0,1)+tile(m,1,1); art=full(up)+full(right)+full(ne)
H,V=0x40,0x80
def fl(h,v): return [(i^(1 if h else 0)^(2 if v else 0))|(H if h else 0)|(V if v else 0) for i in range(4)]
maps=[fl(0,0),fl(0,0),fl(0,0),fl(0,1),fl(0,1),fl(1,1),fl(1,0),fl(1,0)]
'''
pre=src[:src.index("open(\"src/arrow13.s\"")]; pre=pre.replace(src[a:b],new).replace("ARROW_ART             ; 8 tiles, our own drawing: up (left half), right (upper half), up and right","ARROW_ART             ; 3 x 4 tiles, our own drawing: up, right, up and right")
exec(pre)

t=open("src/arrowdata.inc").read(); i=t.index(".macro ARROW_TABLES"); j=t.index(".endmacro",i); L=t[i:j].rstrip("\n").split("\n"); assert len(L)==1+24,len(L)      # the sixth table, the way to the ship, has a place of its own
open("src/arrowdata.inc","w").write(t[:i]+"\n".join(L[:21])+"\n.endmacro\n.macro ARROW_SHIP\n"+"\n".join(L[21:])+"\n"+t[j:])
