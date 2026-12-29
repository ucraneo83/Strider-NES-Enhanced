; Sword against enemies (fixed bank)
.ifndef NO_COMBAT
  upto $EA04
  bne @shot                 ; (the original took a detour here)
  ldy $04DA
  cpy #$FF
  bne :+
  asl a
: asl a
  sta $056A
@shot:
  lda $78
  sta $0B
  lda $7B
  jsr @point
  pla
  sta $056A
  fill $EA24                ; entry: no shot on the screen
  lda swordX
  ora swordY
  ora $04D5
  beq @out
  lda swordX
  sta $0B
  lda swordY
  ldy sliding
  bne @point
  ldy charge
  bne @point
  sec
  sbc headHeight            ; the original's hit point: level with the top of the head
  ldy climbing
  bne @point
  ldx #BLADE                ; from there down over the whole blade
  .byte $2C                 ; skips the next instruction
@point:                     ; A = height to test at
  ldx #0
  sta $0C
  ldy #$1A
  lda ($F1),y
  and #7
  asl a
  tay
  jsr swordBox
  ldy #$28
  lda ($F1),y
  jsr $EA6D
  sta $0A
@out:
  fill $EA65

; --- the hit point is there while the blade is drawn (swing 2 to 7; the original: 2 and 3), also under a low roof
  upto $EBEB
  ldy trick
  beq :+
  lda #0
: lsr a
  sta $07
  tay
  dey
  cpy #3
  bcs @pose
  jsr $EE9A
  lda #0
  ldy climbing
  cpy #1
  beq @x
  lda facing
  cpy #2
  bne :+
  eor #3
: lsr a
  lda #$18
  bcs @x
  lda #$E8
@x:
  clc
  adc playerX
  sta swordX
  lda playerY
  cpy #2
  bne :+
  clc
  adc #$10
: sta swordY
@pose:
  lda jumpTimer
  beq @ground
  lda facing
  lsr a
  lda #$54
  bcc $EC8F
  lda #$59
  bne $EC8F
@ground:
  lda lowRoof
  bne $EC69
  lda pad
  and #4
  beq $EC75
  bne $EC64
.ifndef NO_CACHE
  .include "tilecache_b2.s"
.endif
  fill $EC64
.endif
.ifndef NO_CACHE
  upto $EE73
  jmp picture80
  upto $EE7E
  jmp picture84
.endif
