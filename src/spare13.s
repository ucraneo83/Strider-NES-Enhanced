; Bank 13: the spare copy of the sprite list (docs/PERFORMANCE.md, "Frozen figures").
; A step that is late is followed by the next one at once, and the next picture then falls into the building of its list.
; That picture shows this copy: the last finished list. Called by stepEnd after every step, returns to the main loop.
; A step that ends with an unfinished list is a speech or another scene that began in the middle of it: the list is not finished
; before the scene is over, so it is sent as it is ($0700), as the original does.
.ifndef NO_SHOWN
  upto $9F10
spareMake:
  lda $FD
  beq :+
  lda #7
  bne @set                  ; always
: lda $4B
  cmp $4C
  beq @done                 ; in time: the next picture finds the finished list itself
  ldx #0
: .repeat 16, i
    lda $0700+i,x
    sta SPARE+i,x
  .endrepeat
  txa
  clc
  adc #16
  tax
  bne :-
  lda #>SPARE
@set:
  sta spareReady
@done:
  jmp $C523                 ; the original's first call of a step
  .assert * <= $9F90, error, "into the arrow's patterns"
.endif
