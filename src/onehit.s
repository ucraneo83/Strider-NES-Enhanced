; One swing hits an enemy once. The blade is there for 6 steps and an enemy cannot be hit again while +16 counts down from 10, but
; bosses count it down twice in every step, so one swing hit them twice (builds 3 to 16, Plus 1 to 8). In 64 empty bytes of the fixed bank.
.ifndef NO_COMBAT
  upto $FF40
swordThere:                 ; for the figure at ($F1): Z set if there is no sword, or if this swing has already hit him
  lda #0
  ldy swing
  beq @new                  ; sliding, not a swing
  lda swingNo
  ldy #hitBySwing
  cmp ($F1),y
  bne @new
  lda #0
  rts
@new:
  tay
  lda swordX
  ora swordY
  beq @none
  sty swordTest             ; (keeps Z)
@none:
  rts
hitMark:                    ; the game's own test, for shots and the sword; keeps its answer
  jsr $EA6D
  pha
  lda $0216,x
  cmp #10                   ; just hit
  bne :+
  lda swordTest
  sta $0200+hitBySwing,x
: lda #0
  sta swordTest
  pla
  rts
  .assert * <= $FF80, error, "too long"
.endif
