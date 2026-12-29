#!/bin/bash
# test/phys_all.sh <rom> <name>: every physics group, three emulators at a time; prints one report
cd "$(dirname "$0")/.."; mkdir -p build/p; export ROMF=$1 TAIL=60; n=$2; rm -f build/p/$n.*
one() { env SET=$1 SIDE=$2 HALF=$3 test/run.sh physics.lua $n.$1$2$3 > build/p/$n.$1$2$3; }
export -f one; export n
st=build/s/$(sha1sum < "$1" | cut -c1-8)/start.mss; [ -f "$st" ] || TAIL=1 test/run.sh start.lua $n.start || exit 1
printf '%s\n' walls "tri L A" "tri L B" "tri R A" "tri R B" ceil slope | xargs -P$([ $(cut -d. -f1 /proc/loadavg) -ge 8 ] && echo 1 || echo 3) -I{} bash -c "one {}"
cat build/p/$n.walls build/p/$n.ceil build/p/$n.slope build/p/$n.tri?? | grep -v ^PASS
