import sys; O=sys.argv[1]; exec(open("tools/routes/routes.py").read())
F2=lambda a:A[0x3C000+a-0xC000]; ST=[tuple(F2(0xDE41+4*i+j) for j in range(4)) for i in range(15)]; print("starts",[(a,b,c,d) for a,b,c,d in ST])
cellof=lambda t:(t[0]*32+t[2]//8,t[1]*30+t[3]//8)
at=lambda c,r,x,y:(c*32+x//8,r*30+y//8)
# bosses: routine $F559, the fight begins when the camera stands at the left edge of the room in byte 6 (Matic: 6,7 to 7,7)
ITEM={0:{"file1":at(4,3,176,96),"file2":at(1,2,192,64),"file3":at(1,1,112,64),"key4":at(5,0,208,96),"boss":at(1,7,200,190)},
 2:{"key2":at(4,6,144,160),"aqua":at(0,4,112,192)},3:{"magnet":at(7,0,112,192),"attack":at(4,7,104,192),"boss":at(2,7,128,190)},
 9:{"file4":at(3,3,112,64)},4:{"boss":at(1,6,200,190),"matic":at(6,7,230,190)},10:{"exit":at(1,6,112,190)},7:{"exit":at(1,7,112,190)},8:{"key5":at(3,1,128,160),"end1,0":at(1,0,48,190)},6:{}}
START={0:[0],2:[2],3:[3],9:[9],4:[4,11],10:[10],7:[7],8:[8]}
T=[("Kazakh",0,0,{1},0,0,["file1","file2"]),("Egypt",2,2,{1},0,0,["aqua"]),("Egypt",2,2,{1},0,1,["key2"]),("Kazakh",0,0,{1,2},0,1,["file3"]),("Japan",9,9,{1,2},0,1,["file4"]),
 ("China",3,3,{1,2},0,1,["magnet","attack"]),("Kazakh",0,0,{1,2},1,1,["key4"]),("China",3,3,{1,2,4},1,1,["boss","attack"]),("Kazakh",0,0,{1,2,3,4},1,1,["boss"]),
 ("Africa",4,4,{1,2,3,4},1,1,["boss"]),("LA",7,7,{1,2,3,4},1,1,["exit"]),("LA2",8,8,{1,2,3,4},1,1,["key5","end1,0"]),("Australia",10,10,{1,2,3,4,5},1,1,["exit"]),
 ("Africa from Australia",4,11,{1,2,3,4,5},1,1,["matic"])]
ALLW={}
for n,S,s,h,m,q,it in T:
    a=cellof(ST[s]); g,L,ways=solve(S,h,[(k,*a,*ITEM[S][k]) for k in it],m,q); ALLW.setdefault((S,s),{}).update(ways)
    for k,v in ways.items(): print("%-22s keys %-10s %s%s  %-8s %s"%(n,"".join(map(str,sorted(h))),"magnet " if m else "","aqua" if q else "",k,"NOT REACHED" if not v else "%4d  %s"%(len(v),rooms(v))))
g=grid(6,{1,2,3,4,5}); a=cellof(ST[6]); L=links(6); draw(g,L,{},{"START":a,**{"%02X"%o[3]:at(c,r,o[1],o[2]) for c,r,o in PL["objects"](6)}},3).save(O+"/w6.png")
for (S,s),ways in ALLW.items():
    if S in (8,10,4): draw(grid(S,{1,2,3,4,5}),links(S),ways,{**ITEM[S],"START":cellof(ST[s])},2).save(O+"/w%d_%d.png"%(S,s))
