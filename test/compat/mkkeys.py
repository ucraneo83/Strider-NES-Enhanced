# makes the key files. Mednafen's own keys: W A S D pad, keypad 3 = A, keypad 2 = B, Enter = Start, Tab = Select, F9 = snapshot, Esc = quit
import sys
SC=dict(up=(26,119),left=(4,97),down=(22,115),right=(7,100),a=(91,0x4000005B),b=(90,0x4000005A),start=(40,13),select=(43,9),shot=(66,0x40000042),quit=(41,27))
def make(name,ev): open(name,"w").write("".join("%d %d %d %d\n"%(int(t*1000),int(d*1000),*SC[k]) for t,d,k in ev))
taps=lambda a,b: [(a+i*0.7,0.08,"a") for i in range(int((b-a)/0.7))]
g=[(4,.1,"shot"),(5,.1,"start")]+taps(30,68)+[(74,.1,"shot"),(75,1,"right"),(76.5,.1,"select"),(80,.1,"shot")]
make("mclassic.keys",g+[(81,.1,"select"),(85,.6,"left"),(86,.1,"shot")])
make("mplus1.keys",g+[(81,.1,"start"),(83,.1,"shot"),(84,.1,"start"),(88,.1,"select"),(92,.1,"shot")])
make("mplus2.keys",[(4,.1,"shot"),(5,.1,"quit")])
f=[(5,.1,"start")]+taps(30,68)+[(72,14,"right")]+[(72.1+i*.14,.06,"b") for i in range(98)]+[(73+i*1.5,.2,"a") for i in range(9)]+[(76+i*1.1,.05,"shot") for i in range(9)]
make("mfight.keys",sorted(f)+[(87,.1,"quit")])
