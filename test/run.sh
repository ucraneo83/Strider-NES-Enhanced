#!/bin/bash
# test/run.sh <script.lua> <name>     env: ROMF (ROM to run), TMO (seconds)
R=$(cd "$(dirname "$0")/.." && pwd); out=$R/build/t/$2
mkdir -p "$out/home/Saves" "$out/home/Firmware"; rm -f "$out"/*.png "$out"/log.txt
cp "${ROMF:-$R/rom/strider.nes}" "$out/t.nes"
export OUT=$out ST=$R/test STATES=$R/build/s/$(sha1sum < "$out/t.nes" | cut -c1-8); mkdir -p "$STATES"
nice -n 10 ${MESENH:-$HOME/ff1-work/harness/mesenh} "$out/home" "$out/t.nes" "$R/test/$1" "${TMO:-120}" >/dev/null 2>&1
rc=$?; tail -${TAIL:-40} "$out/log.txt"; exit $rc
