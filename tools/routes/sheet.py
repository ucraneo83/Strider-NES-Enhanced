import sys; O=sys.argv[1]; src=open(O+"/route/world.py").read(); exec(src[:src.index("T=[(")]); from PIL import ImageFont
font=ImageFont.load_default(20); small=ImageFont.load_default(15)
P=[("1. KAZAKH: FILES 1 AND 2",0,0,{1},0,0,{"file1":"FILE 1","file2":"FILE 2"}),("2. EGYPT: AQUA BOOTS, THEN KEY 2",2,2,{1},0,1,{"aqua":"AQUA BOOTS","key2":"KEY 2"}),("3. KAZAKH: FILE 3 (KEY 2)",0,0,{1,2},0,1,{"file3":"FILE 3"}),
 ("4. JAPAN: FILE 4",9,9,{1,2},0,1,{"file4":"FILE 4"}),("5. CHINA: MAGNET BOOTS",3,3,{1,2},0,1,{"magnet":"MAGNET BOOTS"}),("6. KAZAKH: KEY 4 (MAGNET BOOTS)",0,0,{1,2},1,1,{"key4":"KEY 4"}),
 ("7. CHINA: BOSS, KEY 3 (KEY 4)",3,3,{1,2,4},1,1,{"boss3,1":"BOSS, KEY 3"}),("8. KAZAKH: BOSS, FILE 5 (KEY 3)",0,0,{1,2,3,4},1,1,{"boss5,6":"BOSS, FILE 5"}),("9. AFRICA: BOSS, FILE 6 (AQUA BOOTS)",4,4,{1,2,3,4},1,1,{"boss5,4":"BOSS, FILE 6"}),("10. LOS ANGELES, 2ND PART: KEY 5",8,8,{1,2,3,4},1,1,{"key5":"KEY 5"})]
ITEM[8]["key5"]=at(3,1,128,160); col=[(255,80,40),(255,200,40)]; K=2; W0,H0=256*K+16,240*K+44; sh=Image.new("RGB",(W0*4,H0*3),(30,30,30))
for i,(t,S,s,h,m,q,it) in enumerate(P):
    a=cellof(ST[s]); g,L,ways=solve(S,h,[(k,*a,*ITEM[S][k]) for k in it],m,q); im=draw(g,[],{},{},K); d=ImageDraw.Draw(im)
    for j,(k,v) in enumerate(ways.items()):
        o=j*2
        for x,y in v or []: d.rectangle([x*K+o,y*K-3+o,x*K+2+o,y*K-1+o],fill=col[j])
        x,y=ITEM[S][k]; d.ellipse([x*K-7,y*K-7,x*K+7,y*K+7],outline=col[j],width=3); tw=len(it[k])*8; d.text((min(x*K+10,508-tw),y*K-22),it[k],font=small,fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0))
    d.text((a[0]*K-10,a[1]*K+3),"START",font=small,fill=(255,255,255),stroke_width=2,stroke_fill=(0,0,0)); X,Y=(i%4)*W0+8,(i//4)*H0; sh.paste(im,(X,Y+34)); ImageDraw.Draw(sh).text((X,Y+8),t,font=font,fill=(255,255,255))
d=ImageDraw.Draw(sh); d.text((2*W0+12,2*H0+60),"11. AUSTRALIA (KEY 5): MATIC\n12. RED DRAGON\n\nROUTES FOR THESE TWO ARE NOT WORKED OUT YET.\n\nBLUE = WALLS, DARK RED = SPIKES, BRIGHT BLUE = WATER,\nPINK = LIFT TUBES. WORKED OUT FROM THE GAME'S DATA,\nNOT PLAYED THROUGH.",font=small,fill=(230,230,230)); sh.save("/mnt/d/ClaudeCode/StriderEnhanced/routes.png"); print(sh.size)
