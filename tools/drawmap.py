import sys
from PIL import Image, ImageDraw
L=open(sys.argv[1]).read().split(); k=int(sys.argv[3]) if len(sys.argv)>3 else 4
C={'0':(16,16,24),'1':(60,200,90),'2':(200,200,60),'3':(150,150,160),'F':(90,140,255),'C':(255,60,60),'D':(255,120,0),'4':(160,80,200),'7':(255,0,255),'9':(0,220,220),'A':(0,180,220),'B':(0,140,220),'E':(255,180,180)}
im=Image.new("RGB",(len(L[0])*k,len(L)*k)); d=ImageDraw.Draw(im)
for y,r in enumerate(L):
    for x,c in enumerate(r): d.rectangle([x*k,y*k,x*k+k-1,y*k+k-1],fill=C.get(c,(255,255,255)))
for i in range(8): d.line([(i*32*k,0),(i*32*k,im.size[1])],fill=(80,0,0)); d.line([(0,i*30*k),(im.size[0],i*30*k)],fill=(80,0,0)); d.text((2,i*30*k+2),"y%d"%(i*240),fill=(255,255,255)); d.text((i*32*k+30,2),"x%d"%(i*256),fill=(255,255,255))
im.save(sys.argv[2])
