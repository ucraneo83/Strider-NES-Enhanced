; Speed: one sprite off the screen, Y to the next one (Z set after the last)
.ifdef NO_PHYSICS
  .ifndef NO_CACHE
  upto $E6CA
  .include "tilecache_b1.s"
  .endif
  upto $E7EA
.endif
hideOne:
  lda #$F8
  sta $0700,y
  iny
  iny
  iny
  iny
  rts
.ifdef NO_COMBAT
  .ifndef NO_CACHE
  .include "tilecache_b2.s"
  .endif
.endif
  fill $E830
