; Enhanced Plus, bank 2: the title's cursor and the line with the slot
  upto $BF24
texts2:
tLevel: .byte "LEVEL 10"
tEmpty: .byte "EMPTY   "
tErase: .byte "ERASING "
tSlot:  .byte "SLOT 1 "
show:
  lda $5C                   ; the cursor, as the original at $C66A
  asl a
  asl a
  asl a
  asl a
  adc #$96                  ; one row higher
  tay
  ldx #8
@cursor:
  tya
  sta $07E0,x
  txa
  lsr a
  lsr a
  ora #$E0
  sta $07E1,x
  lda #1
  sta $07E2,x
  txa
  asl a
  adc #$3E
  sta $07E3,x
  dex
  dex
  dex
  dex
  bpl @cursor
  lda $54                   ; the title ends with this step: leave nothing for the next screen
  and #$10
  bne @quiet
  ldx $04CD
  dex
  beq @quiet
  ldy shown
  lda hold
  cmp #ERASE/2
  bcc :+
  ldy #tErase+7-texts2
:
  ldx #7
: lda texts2,y
  sta slotText+7,x
  dey
  dex
  bpl :-
  ldx #6
: lda tSlot,x
  sta slotText,x
  dex
  bpl :-
  lda slotSel
  clc
  adc #'1'
  sta slotText+5
  iny                       ; from $FF: the text was LEVEL 10
  bne :+
  lda shownLevel
  cmp #9
  bcs :+
  adc #'1'
  sta slotText+13
  lda #' '
  sta slotText+14
: lda #<slotText            ; the picture interrupt writes it
  sta $4F
  lda #>slotText
  sta $50
  lda #<SLOT_AT
  sta $4D
  lda #>SLOT_AT
  sta $4E
  lda #15
  sta $51
@quiet:
  ldx beep
  lda #0
  sta beep
  rts
  .assert * <= SAVE_ENTRY, error, "bank 2 is full"
  .res SAVE_ENTRY - *, 0
  lda #$BF
  pha
  txa
  pha
  rts
