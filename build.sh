#!/bin/bash
# build.sh [plus]: verify the original ROM, assemble, check, write "build/u/Strider - Enhanced.nes"
# or, with "plus", "build/p/Strider - Enhanced Plus.nes" (save slots, battery memory)
set -e; cd "$(dirname "$0")"
D=build/u; N="Strider - Enhanced.nes"
if [ "$1" = plus ]; then D=build/p; N="Strider - Enhanced Plus.nes"; DEFS="$DEFS -D PLUS"; fi
mkdir -p $D
echo "7b482029bb0bd4f32eaca9a4896fd4e8dd0c04d0  rom/strider.nes" | sha1sum -c --quiet
python3 -I tools/mapsets.py rom/strider.nes $D/mapsets.inc
python3 -I tools/ribbon.py assets/ribbon_letters.txt $D/ribbon.inc
ca65 -g -I src -I $D $DEFS -o $D/s.o src/strider.s
ld65 -C src/strider.cfg -Ln $D/s.lbl -o "$D/$N" $D/s.o
python3 -I tools/refs.py rom/strider.nes "$D/$N"
python3 -I - "$D/$N" <<'P'
import sys, zlib
a=open("rom/strider.nes","rb").read(); b=open(sys.argv[1],"rb").read()
assert len(a)==len(b)==262160, len(b)
d=[i for i in range(16,len(a)) if a[i]!=b[i]]
r=[]
for i in d:
    if r and i-r[-1][1]<=4: r[-1][1]=i
    else: r.append([i,i])
for s,e in r:
    k=(s-16)//0x4000; f=lambda x:(x-16)%0x4000+(0xC000 if k==15 else 0x8000)
    print("bank %2d $%04X-$%04X"%(k,f(s),f(e)))
print("%d bytes changed, CRC32 %08X"%(len(d),zlib.crc32(b)))
P
