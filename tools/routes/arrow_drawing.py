# preview: our own 16 x 16 arrow in Strider's picture, and the route to file 1 with the arrow the player would see on the way
import sys; O=sys.argv[1]; sys.argv=["x",O]
exec(open(O+"/scripts/route.py").read().split("d=ImageDraw.Draw(im); col=")[0])
UP=["......##......",".....####.....","....######....","...########...","..##########..",".############.","##############",".....####.....",".....####.....",".....####.....",".....####.....",".....####.....",".....####.....","............  "[:14]]
DG=["....##########","....##########",".....#########","......########","......########",".....#########","....#####.####","...#####...###","..#####.....##",".#####........","#####.........","####..........",".##...........",".............."]
def art(dx,dy):
    g=DG if dx and dy else UP; im=Image.new("RGBA",(16,16),(0,0,0,0))
    for y,l in enumerate(g):
        for x,c in enumerate(l):
            if c=="#":
                for j in (-1,0,1):
                    for i in (-1,0,1):
                        if im.getpixel((x+1+i,min(15,y+1+j)))[3]==0: im.putpixel((x+1+i,min(15,y+1+j)),(0,0,0,255))
    for y,l in enumerate(g):
        for x,c in enumerate(l):
            if c=="#": im.putpixel((x+1,y+1),(252,252,252,255))
    if dx and dy:
        if dx<0: im=im.transpose(Image.FLIP_LEFT_RIGHT)
        if dy>0: im=im.transpose(Image.FLIP_TOP_BOTTOM)
        return im
    return im.rotate({(0,-1):0,(1,0):-90,(-1,0):90,(0,1):180}[(dx,dy)])
st=Image.open(O+"/art/p1-stage.png").convert("RGB"); a=art(1,0); st.paste(a,(44,24),a); st=st.resize((768,720),0)
p=near(goals["file 1"]); path=[]; q=p
while q is not None: path.append(q); q=D[q]
path=path[::-1]; d=ImageDraw.Draw(im)
for x,y in path: d.rectangle([x*K+1,y*K-1,x*K+3,y*K+1],fill=(200,60,30))
cut=[(u,w) for u,w in zip(path,path[1:]) if abs(u[0]-w[0])+abs(u[1]-w[1])>1]
for i,k in enumerate((8,55,len(path)-75,len(path)-48,len(path)-12)):
    pass
seen=None; last=-99
for k in range(4,len(path)-10):                                 # direction over the next stretch, as the arrow would show it
    u,w=path[k],path[min(len(path)-1,k+9)]; dx,dy=w[0]-u[0],w[1]-u[1]; v=((dx>2)-(dx<-2),(dy>2)-(dy<-2))
    if v!=(0,0) and v!=seen and k-last>9:
        s=art(*v).resize((32,32),0); im.paste(s,(u[0]*K-14,u[1]*K-44),s); seen=v; last=k
g=goals["file 1"]; d.ellipse([g[0]*K-7,g[1]*K-7,g[0]*K+9,g[1]*K+9],outline=(255,190,40),width=3); d.text((g[0]*K+14,g[1]*K-6),"FILE 1",fill=(255,255,255)); d.text((start[0]*K-14,start[1]*K+12),"START",fill=(255,255,255))
im=im.crop((0,240,768,540)); s=Image.new("RGB",(768*2+12,720),(60,60,60)); s.paste(st,(0,0)); s.paste(im.resize((768,300)),(780,210)); ImageDraw.Draw(s).text((790,185),"KAZAKH, LOWER PART: THE WAY TO FILE 1, FROM THE GAME'S OWN DATA",fill=(255,255,255)); s.save("/mnt/d/ClaudeCode/StriderEnhanced/arrow-preview.png")
