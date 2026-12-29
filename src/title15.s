; Fixed bank, version without save slots: the title begins (title5.s); Plus has this in save15.s
  upto $C5DA
  lda #<(5-8)
  jsr $C12D
  jsr titleStart
  lda #6
  jsr $C12D
  jsr $C023
  lda #0
  jsr $C037
  jsr $C523
  jmp $C603
callGoal:
  lda #<(5-8)
  jsr $C12D
  jsr goalText
  lda #<(1-8)
  jmp $C12D
  fill $C603
