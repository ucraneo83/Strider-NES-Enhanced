#!/bin/bash
# test/batch.sh: the emulator tests for a release, most important first. Needs a ticket. pool.sh keeps the load limits.
cd "$(dirname "$0")/.."; N="build/u/Strider - Enhanced.nes"; O=rom/strider.nes
step() { echo "=== $1"; }
step "start states"; ROMF="$N" TMO=100 test/run.sh start.lua st | tail -2
step "tile memory, bank, blade"; ROMF="$N" NEW=1 TMO=100 test/run.sh cache.lua c1; ROMF="$N" NEW=1 SEED=22 TMO=100 test/run.sh cache.lua c2
step "is the new RAM free in the original"; ROMF=$O NEW=0 TMO=100 test/run.sh cache.lua o1; ROMF=$O NEW=0 BOOT=1 TMO=100 test/run.sh cache.lua o2
step "tiles on the screen"; for r in "$O" "$N"; do ROMF="$r" TMO=110 test/run.sh tiles.lua "t$(basename "$r" .nes | cut -c1-4)"; done
step "late pictures, sprites per line"; for r in "$O" "$N"; do ROMF="$r" TMO=110 test/run.sh gfx.lua "g$(basename "$r" .nes | cut -c1-4)"; done
