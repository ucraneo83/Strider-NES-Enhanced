; Sound driver, bank 0: the counters of a channel. $2C/$2D points to it ($0400, $041F, $043E, $045D), so X = $2C will do.
; Same values to the sound chip in the same order (test/sound.py)
.ifndef NO_SOUND
  upto $824C
  ldx $2C
  inc $0418,x
  inc $041D,x
  jmp $825E
  fill $825E
.endif
