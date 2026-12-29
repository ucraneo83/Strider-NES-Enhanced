; Helper in unused space at the end of the fixed bank
  upto $FFAC
wallBehind:                 ; solid within 40 px behind the player? carry set, A = 0
  lda playerX
  pha
  ldy #5
@step:
  tya
  pha
  lda facing
  lsr a
  lda #8
  bcc :+
  lda #$F8
: clc                       ; facing right: look left, and the other way round
  adc playerX
  sta playerX
  jsr tileAt
  and #3
  cmp #3
  beq @found                ; carry set
  pla
  tay
  dey
  bne @step
  clc
  bcc @end
@found:
  pla
@end:
  pla
  sta playerX
  lda #0
  rts
  fill $FFE0
