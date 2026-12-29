; Enhanced Plus, fixed bank: the title's loop, shorter than the original, and the calls of the code in the other banks
  upto $C5DA
  lda #<(5-8)
  jsr $C12D
  jsr titleStart
  lda #<(13-8)
  jsr $C12D
  jsr arrowLoad
  lda #6
  jsr $C83A                 ; sets $5E too
  jsr $C023
  lda #0
  jsr $C037
  jsr $C523
titleLoop:
  jsr $C52D
  lda $54
  asl a
  asl a
  bmi titleSelect
  asl a
  bmi titleBegin
titleWait:
  lsr $45                   ; bit 0 off
  asl $45
  jsr $C023
  jsr $C853
  jsr $C54C
  jsr $C81A
  jsr titleStep
  dec $04CD
  bne titleLoop
  dec $04CE
  bpl titleLoop
  lda #$0C                  ; nothing pressed: the story
leaveTitle:                 ; $C631, called from $C736 too
  sta $CB
  lda #$80
  sta $04D0
  jmp $C705
titleBegin:
  ldx #<(begin-1)
  jsr callSave
  jmp $C6AF
titleSelect:
  lda #$2B
  jsr $C037
  lda $5C
  eor #1
  sta $5C
  sta $04D6
  bpl titleWait
titleStep:
  ldx #<(step-1)
  jsr callSave
  ldx #<(show-1)
  lda #<(2-8)
  jsr callBank
  txa
  beq sumEnd
  jmp $C037
checkSave:                  ; after every step
  ldx saveSlot
  beq sumEnd
  bmi @save
  jsr progressSum
  cmp savedSum
  bne @save
  jmp arrowStep             ; in the battery memory (arrow13.s)
@save:
  ldx #<(doSave-1)
callSave:
  lda #<(5-8)
callBank:
  jsr $C12D
  jsr SAVE_ENTRY
  lda $5E
  jmp $C12D
progressSum:                ; carry chain included, only compared with itself
  ldx #4
  lda #0
  clc
: adc level,x
  dex
  bpl :-
sumEnd:
  rts
menuKey:                    ; the pause menu goes on, or Start opens the map
  ldx #<(menuEntry-1)
  jsr callSave
  txa
  bne :+
  jmp $A79F
: jmp mapMain
  fill $C6A6
  upto $C737
  .word leaveTitle
