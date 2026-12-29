; Scrolling, fixed bank (see scroll1.s). $A5/$A6 is the first loaded row. A step down loads the row that takes the
; place of the old first row and moves on afterwards; the original moved on first.
.ifndef NO_SCROLL
  ; The original did not send the colours of a row when the first loaded row had just become the first of a room: it had
  ; moved on before loading, and they were wrong then. Now the row is loaded first and they are right: always send them.
  upto $C9F2
  jmp $CA09
  upto $CAB9
  lda #$80                  ; colours of a column: never one row more
; One colour byte is 32 lines high. When the first loaded row is not a multiple of 32, the top and the bottom of the
; screen share a byte. The original put the two together at one of three such heights only; at the others the
; bottom's colours went over the top's.
  upto $CAC8
  beq $CAED                 ; no whole byte: still the shared one
  upto $CAF3
.ifndef NO_HALF
  and #$10
.else
  and #$18
.endif
  beq $CB20
  bne $CAFD                 ; always
  fill $CAFD
.endif
.ifndef NO_CACHE
  upto $CB2A                ; 21 bytes nothing refers to
lookCell3:
  lda $DE85,y               ; shape of the 8 px cells
  bcs :+
  lsr a
  lsr a
  lsr a
  lsr a
: and #$0F
  jmp lookStore
stageChanged:
  jsr $DDF7                 ; the original's call: start position of the stage
  jmp stageStart
  fill $CB3F
  upto $CD37                ; runs once for a stage; $CD3E is passed in every picture
  jsr stageChanged
  upto $CE92
  jmp mapChanged
.endif
.ifndef NO_SCROLL
  upto $CECF
  jsr stepDone
.endif
.ifndef NO_ROWS                 ; see rows.s
  upto $CFBC
  ldx #$40
  jsr allColours
  beq $CFCF                 ; always
lookNew:                      ; tile look-up (tilecache_b.s): remember what is looked up
  lda $07
  and #$F8
  ora $0A
  sta tileTagA,x
  jmp lookNew2
  fill $CFCF
  .ifndef NO_HALF
  upto $D019                  ; the game's own copy of the colours, the same rule
  .byte $10
  upto $D08B
  .byte $10
  .endif
  upto $D0AF
  ldx #$60
  jsr rowColours
  jmp $D0D6
.ifndef NO_LAZY
colourColumn:                 ; X = 0: first half ($0380), $40: second ($03C0). The 8 colour bytes of the column at $A2
  stx $09
  lda $0101
  cpx #0
  beq :+
  lda $0161
: jsr $D952
  lda $A2
  lsr a
  lsr a
  lsr a
  lsr a
  lsr a
  ora $09
  jmp columnBytes
.endif
  fill $D0D6
  .ifndef NO_LAZY
  ; When he turned round, or the map changed to the next page up or down, the original worked out the colours of two whole
  ; screens at once. Only a change to the next page sideways needs them all.
  .ifndef NO_SHOWN
  upto $D11B
  .word $D3B5
  .endif
  upto $D179
  jmp turned2
  upto $D183
  jmp turned2
  upto $D18A
  jsr nextColumn2
  fill $D192
  .ifndef NO_SHOWN
  upto $D1B1
  .word $D3B5
  .endif
  .endif
  upto $D1FB
  ldx #0
  jsr allColours
  jmp $D20F
.ifndef NO_LAZY
turned1:
  ldx #0
  stx colsValid
  jsr colourColumn
  jmp $D228
.endif
  fill $D20F
  upto $D217
  ldx #0
  jsr rowColours
  jmp $D228
.ifndef NO_LAZY
turned2:
  ldx #$40
  jsr colourColumn
  jmp $D0D6
.endif
  fill $D228
  .ifndef NO_LAZY
  upto $D2BD
  jmp turned1
  upto $D2C7
  jmp turned1
  upto $D2CE
  jsr nextColumn1
  fill $D2D6
  .endif
.endif
