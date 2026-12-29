#!/bin/bash
# mdf.sh <rom> <keys file> <dir> <seconds>
cd ~/strider-emu; R=$PWD/root; mkdir -p $3/home
LD_LIBRARY_PATH=$R/usr/lib/x86_64-linux-gnu LD_PRELOAD=$PWD/keys.so KEYS=$PWD/$2 HOME=$PWD/$3/home MEDNAFEN_HOME=$PWD/$3/home SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy nice -n 10 timeout -k 3 $4 $R/usr/games/mednafen -video.driver softfb -video.fs 0 -nes.input.port1 gamepad -sound.driver sdl $PWD/$1 > $3/out.txt 2>&1
echo "== Mednafen $2 (exit $?)"; grep -i -E "PRG|mapper|battery|error|region|WRAM|NVWRAM|rate" $3/out.txt | head -12; find $3/home -name "*.png" -o -name "*.sav" | sort
