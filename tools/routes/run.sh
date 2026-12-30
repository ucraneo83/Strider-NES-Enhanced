#!/bin/sh
# tools/routes/run.sh world|fields <out folder>: builds the two calculators and runs the script (a few seconds, one core; needs rom/strider.nes, Pillow)
cd "$(dirname "$0")/../.." && mkdir -p build/routes "$2" && for p in solve field; do g++ -O2 -w -o build/routes/$p tools/routes/$p.cpp || exit 1; done; exec python3 tools/routes/$1.py "$2" $3
