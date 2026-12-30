; Enhanced Plus, bank 5: the three save slots (docs/SAVING.md)
; A slot has two copies of 8 bytes: mark, number, the five bytes of progress, checksum. A save goes into the older
; copy and its mark is written last, so the newer one stays whole when the power goes at any moment.
MARK = $53
rec     = $6000             ; slot x 16 + copy x 8
recX    = $6030
slotSel = $6031             ; slot shown on the title, 0 to 2
beep    = $6032             ; sound for the title, 0 = none
hold    = $6033             ; how long Select is held
shown   = $6034             ; last letter of the text about the slot (save2.s)
shownLevel = $6035          ; from 0
slotText = $6040            ; 15 letters for the picture interrupt

  .include "map5.s"
  upto $BA1E
  UNPACK_3
  .assert * <= $BAB6, error, "into a map"
  upto $BEBC
checkSum:                   ; X = copy
  lda #$5A
  ldy #6
: asl a
  adc #0
  eor rec+1,x
  inx
  dey
  bne :-
  ldx recX
  rts
findSlot:                   ; A = slot. Z set: X = its newest copy. Z clear: empty
  asl a
  asl a
  asl a
  asl a
  sta recX
  tax
  jsr valid
  bne @second
  jsr other
  jsr valid
  bne @first
  lda rec+1,x               ; the numbers differ by exactly 1, so the carry does not matter
  sbc rec+1-8,x
  bpl @found
@first:
  jsr other
@found:
  lda #0
  rts
@second:
  jsr other
valid:                      ; Z set: copy X is whole
  lda rec,x
  eor #MARK
  bne :+
  jsr checkSum
  eor rec+7,x
: rts
  .assert * > $BF00, error, "entries must be on page $BF"

visitEntry:
  jmp visit
menuEntry:
  jmp inMenu
goalEntry:
  jmp goalText
textEntry:
  jmp sendText
doSave:                     ; the progress has changed
  lda saveSlot
  bpl :+
  jsr clearVisits           ; a password was accepted: another game
:
  lda slotSel
  jsr findSlot
  ldy rec+1,x
  iny
  jsr wipeOther
  tya
  sta rec+1,x
  ldy #0
: lda level,y
  sta rec+2,x
  inx
  iny
  cpy #5
  bne :-
  ldx recX
  lda rec+2,x
  and #$0F                  ; the password screen keeps a check in the upper half
  sta rec+2,x
  jsr checkSum
  sta rec+7,x
  lda #MARK
  sta rec,x
  bne takeSum

begin:                      ; GAME START or PASSWORD was chosen
  ldx #4
  lda #0
  sta $54
: sta level,x
  dex
  bpl :-
  lda slotSel
  jsr findSlot
  bne @new
  ldy #0
: lda rec+2,x
  sta level,y
  inx
  iny
  cpy #5
  bne :-
  jsr checkVisits
  bne @chosen
@new:
  jsr clearVisits
@chosen:
  lda $5C
  lsr a
  bcs beginEnd             ; saving starts when the password is accepted (menu.s)
takeSum:
  lda #1
  sta saveSlot
  jsr progressSum
  sta savedSum
beginEnd:
  rts

step:                       ; every picture of the title
  lda $54
  and #3
  beq @look
  clc                       ; right 1 further, left 2 further
  adc slotSel
  cmp #3
  bcc :+
  sbc #3
: sta slotSel
  jsr active
@look:
  lda slotSel
  jsr findSlot
  bne @empty
  lda $47
  and #$20
  beq @letGo
  inc hold
  lda hold
  cmp #ERASE
  bcs @erase
  bcc @level
@erase:                     ; the older copy first: the newer one must not leave it behind
  jsr wipeOther
  jsr wipeOther
  jsr active
@empty:
  lda #tEmpty+7-texts2
  bne @put
@letGo:
  sta hold
@level:
  lda rec+2,x
  sta shownLevel
  lda #tLevel+7-texts2
@put:
  sta shown
  rts
  .assert * <= SAVE_ENTRY, error, "bank 5 is full"
  .res SAVE_ENTRY - *, 0
  lda #$BF                  ; X = low byte of the routine - 1
  pha
  txa
  pha
  rts
