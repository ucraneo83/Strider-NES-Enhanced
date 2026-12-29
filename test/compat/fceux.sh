#!/bin/bash
# fceux.sh <rom> <plan> <dir>
cd ~/strider-emu; R=$PWD/root; export LD_LIBRARY_PATH=$R/usr/lib/x86_64-linux-gnu HOME=$PWD/$3/home OUT=$PWD/$3 PLAN=$PWD/$2.plan TAG=$2 QT_QPA_PLATFORM=offscreen SDL_AUDIODRIVER=dummy SDL_VIDEODRIVER=dummy XDG_RUNTIME_DIR=/tmp
mkdir -p $HOME; nice -n 10 timeout -k 3 ${TMO:-50} $R/usr/games/fceux --sound 0 --loadlua $PWD/fceux.lua $PWD/$1 > $3/out_$2.txt 2>&1; echo "== FCEUX $2 (exit $?)"; cat $3/log_$2.txt 2>/dev/null || tail -5 $3/out_$2.txt
