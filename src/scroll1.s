; Scrolling, bank 1: camera movement and the list of 8 px steps for the screen update.
; The screen memory holds exactly 30 rows. The original loaded the row below the screen as soon as the camera
; reached a multiple of 8 and lost the top row, which was still visible (the strip of garbage at the top).
; Now a vertical step comes when the camera is 4 px past the middle between two rows, so the 30 rows are always
; the nearest ones: none is wrong when the camera rests on a multiple of 8, and at most 4 lines while it moves.
.ifdef NO_CANCEL
  ADDSTEP = $8EB3
.else
  ADDSTEP = addStep           ; fixed bank, scroll15b.s
.endif
.ifndef NO_SCROLL
  upto $8C62
  jsr freeSlot
  lda $0530
  clc
  adc $0512
  sta $0530
  lda $0531
  adc $0513
  bpl :+
  ldy #$81
  clc
  adc #8
  bpl @stepX                ; always
: ldy #1
  cmp #8
  bcc @keepX
  sbc #8
@stepX:
  pha
  tya
  jsr ADDSTEP                 ; adds the step to the list
  pla
@keepX:
  sta $0531
  lda $0532
  clc
  adc $0514
  sta $0532
  lda $0533                 ; camera minus loaded rows: -4 to 3.99
  adc $0515
  bpl :+
  cmp #$FC
  bcs keepRow
  adc #8                    ; carry is clear
  ldy #$82
  bne @stepY                ; always
: cmp #4
  bcc keepRow
  ldy #2
  sbc #8
@stepY:
  sta $0533
  jsr freeSlot
  tya
  jsr ADDSTEP
  jmp $8CCE
freeSlot:
  ldx $0534
  jsr $8CF9
  stx $0534
  rts
keepRow:
  sta $0533
  fill $8CCE
.endif
