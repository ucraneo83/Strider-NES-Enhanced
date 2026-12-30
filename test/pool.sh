#!/bin/bash
# test/pool.sh: runs the commands on stdin, three at a time, or one at a time when the machine is busy (load 8, the WSL Director's limit)
P=3; [ $(cut -d. -f1 /proc/loadavg) -ge 8 ] && P=1
xargs -P$P -I{} bash -c "{}"
