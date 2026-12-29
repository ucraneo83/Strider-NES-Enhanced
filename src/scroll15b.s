; Scrolling, fixed bank, part 2
.ifndef NO_SCROLL
.ifdef NO_SHOWN
  upto $D3A7
  jmp $D3B5                 ; the shared byte is not one of the bottom's (see scroll15.s, $CAF3)
.else
  upto $D3A7                ; not used any more, its two callers go to $D3B5 (scroll15.s)
keepCam:                    ; the end of a step: its camera
  ldx #3
: lda $053B,x
  sta doneCam,x
  dex
  bpl :-
  rts
.endif
  fill $D3B5
.ifndef NO_ROWS
  upto $D4CE
  nop                         ; two entries of the original
  nop
  ldx #0
  jmp buildTiles
.ifndef NO_LAZY
nextColumn2:                  ; a column is due: its colours, and what the original does here
  ldx #$40
  bne :+
nextColumn1:
  ldx #0
: lda colsValid               ; both screens were done when the page changed
  bne :+
  jsr colourColumn
: lda $A5
  lsr a
  lsr a
  and #$38
  sta $07
  rts
.ifndef NO_SHOWN
showNow2:
  jsr showCam
  pla
  tax
  jmp $C2F6
.endif
.endif
  fill $D4F6
.endif
  upto $D560
  sec                       ; a column is 30 tiles, never 31
  nop
  nop
.ifndef NO_ROWS
  upto $D58E
  nop                         ; two entries of the original
  nop
  ldx #$60
  jmp buildTiles
sameBlock:                    ; the block is the one before: copy its tiles
  lda $0134,x
  sta $0138,x
  lda $0135,x
  sta $0139,x
  lda $0136,x
  sta $013A,x
  lda $0137,x
  sta $013B,x
  jmp blockColour
  fill $D5B1
  upto $D5B2
  nop                         ; two entries of the original
  nop
  ldx #0
  jmp buildTiles
.ifdef NO_SHOWN
lookOutside:                  ; tile look-up outside the level: never remembered
  ldx #16
  jmp lookMap
.else
showCam:                      ; the sprites of the last finished step go on the screen: its camera too
  ldx #3
: lda doneCam,x
  sta shownCam,x
  dex
  bpl :-
  rts
.endif
  fill $D5C7
  upto $D5C7
  nop                         ; two entries of the original
  nop
  ldx #$60
  jmp buildTiles
.ifndef NO_CANCEL
addStep:                      ; Y = step. The opposite of the last one still waiting: both are dropped
  ldx $0534
  dex
  bpl :+
  ldx #15
: tya
  eor #$80
  cmp $056E,x
  bne :+
  lda #0
  sta $056E,x
  stx $0534
  rts
: tya
  jmp $8EB3
.endif
  fill $D5EB
.endif
  upto $D6A6
  jmp $D6B2                 ; no special step when the direction changes
stepDone:
  jsr $D4F6                 ; the original's last call
  lda $A4                   ; set by a step down, see below
  bne rowDown
  rts
  fill $D6B2
  upto $D709
  lda #$81
  sta $AC
  sta $A4
  lda #$80
  sta $AE
  rts
rowDown:
  lda #0
  sta $A4
  lda $A5
  clc
  adc #8
  cmp #$F0
  bcc :+
  adc #$0F                  ; next page of 240 lines
  inc $A6
  ldy #$81
  sty $E2
: sta $A5
  rts
.ifndef NO_SPRITEFIX
spriteCopy:
.ifndef NO_SHOWN
  ldy #7
  lda $FD                   ; sprites so far in the list being built; 0 = the list is finished
  beq :+
  ldy spareReady            ; half built: the copy of the last one (spare13.s)
  beq :++                   ; there is none: the picture keeps the sprites it has
: jsr showCam
  lda #0
  sta spareReady
  sta $2003
  sty $4014
: rts
.else
  lda $FD
  bne :+
  sta $2003
  lda #7
  sta $4014
: rts
.endif
.endif
  fill $D747
  rts                       ; the limit check at $D707 leaves through this one
.endif
