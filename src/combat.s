; Attack button and camera (bank 1)
.ifndef NO_COMBAT
attackBuffer1:              ; a B press counts for 6 frames, so one during a swing starts the next
  lda keysNew
  and #$40
  ora bBuffer
  lsr a
  sta bBuffer
  jmp attackBuffer2
.endif
