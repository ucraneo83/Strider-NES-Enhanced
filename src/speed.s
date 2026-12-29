; Speed, bank 1: the list of map triggers. The original checked every entry in full; most lie on
; another map page, and one comparison is enough to see that.
.ifndef NO_COMBAT
; --- camera
  upto $9A8C
  cpx #CAMERA_R
  upto $9A97
  cmp #CAMERA_L
.endif
  upto $9D6A
  jsr findTrigger
  bcc $9D7B
  rts
.ifdef PLUS
passAccepted:               ; from here on the chosen slot belongs to this password's game
  lda #$80
  sta saveSlot
  jmp $9957
.endif
  fill $9D7B
  upto $9E30
findTrigger:                ; Y = entry to start from. Carry clear: Y = the entry the player touches
  lda $0521
  asl a
  asl a
  asl a
  asl a
  ora $0523
  sta $02
nextEntry:
  lda ($09),y
  cmp #$FF
  beq $9E7D                 ; end of the list, carry set
  and #$77
  cmp $02
  beq $9E4C                 ; right page: the original's full check
skipEntry:
  iny
  iny
  bne nextEntry
  fill $9E4C
  upto $9E62
  bcc skipEntry
  upto $9E66
  bcs skipEntry
  upto $9E72
  bcc skipEntry
  upto $9E76
  bcs skipEntry
  upto $9EDF
  jsr findTrigger
  bcs $9F45
  bcc $9EEA
  fill $9EEA
