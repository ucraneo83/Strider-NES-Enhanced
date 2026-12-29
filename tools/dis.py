"""dis.py <bank> <start hex> <end hex>: plain linear 6502 listing"""
import sys, os
M={}
def d(s,mode):
    for p in s.split():
        o,n=p.split(":"); M[int(o,16)]=(n,mode)
d("69:adc 29:and c9:cmp e0:cpx c0:cpy 49:eor a9:lda a2:ldx a0:ldy 09:ora e9:sbc","imm")
d("65:adc 25:and 06:asl 24:bit c5:cmp e4:cpx c4:cpy c6:dec 45:eor e6:inc a5:lda a6:ldx a4:ldy 46:lsr 05:ora 26:rol 66:ror e5:sbc 85:sta 86:stx 84:sty","zp")
d("75:adc 35:and 16:asl d5:cmp d6:dec 55:eor f6:inc b5:lda b4:ldy 56:lsr 15:ora 36:rol 76:ror f5:sbc 95:sta 94:sty","zpx")
d("b6:ldx 96:stx","zpy")
d("6d:adc 2d:and 0e:asl 2c:bit cd:cmp ec:cpx cc:cpy ce:dec 4d:eor ee:inc 4c:jmp 20:jsr ad:lda ae:ldx ac:ldy 4e:lsr 0d:ora 2e:rol 6e:ror ed:sbc 8d:sta 8e:stx 8c:sty","abs")
d("7d:adc 3d:and 1e:asl dd:cmp de:dec 5d:eor fe:inc bd:lda bc:ldy 5e:lsr 1d:ora 3e:rol 7e:ror fd:sbc 9d:sta","abx")
d("79:adc 39:and d9:cmp 59:eor b9:lda be:ldx 19:ora f9:sbc 99:sta","aby")
d("61:adc 21:and c1:cmp 41:eor a1:lda 01:ora e1:sbc 81:sta","izx")
d("71:adc 31:and d1:cmp 51:eor b1:lda 11:ora f1:sbc 91:sta","izy")
d("6c:jmp","ind"); d("90:bcc b0:bcs f0:beq 30:bmi d0:bne 10:bpl 50:bvc 70:bvs","rel")
d("0a:asl 4a:lsr 2a:rol 6a:ror","acc")
d("00:brk 18:clc d8:cld 58:cli b8:clv ca:dex 88:dey e8:inx c8:iny ea:nop 48:pha 08:php 68:pla 28:plp 40:rti 60:rts 38:sec f8:sed 78:sei aa:tax a8:tay ba:tsx 8a:txa 9a:txs 98:tya","imp")
F=dict(imm="#$%02X",zp="$%02X",zpx="$%02X,x",zpy="$%02X,y",abs="$%04X",abx="$%04X,x",aby="$%04X,y",izx="($%02X,x)",izy="($%02X),y",ind="($%04X)",rel="$%04X",acc="a",imp="")
L=dict(abs=3,abx=3,aby=3,ind=3,acc=1,imp=1)
b=open(os.path.expanduser("~/strider/re/bank%02d.bin"%int(sys.argv[1])),"rb").read()
a,e=int(sys.argv[2],16),int(sys.argv[3],16)
while a<e:
    i=a&0x3FFF; o=b[i]
    if o not in M: print("%04X  %02X        .byte"%(a,o)); a+=1; continue
    n,m=M[o]; l=L.get(m,2); r=b[i:i+l]
    v=0 if l==1 else r[1] if l==2 else r[1]|r[2]<<8
    if m=="rel": v=a+2+(v-256 if v>127 else v)
    print("%04X  %-9s %s %s"%(a,r.hex(" "),n,F[m]%v if "%" in F[m] else F[m])); a+=l
    if n in("rts","rti","jmp"): print()
