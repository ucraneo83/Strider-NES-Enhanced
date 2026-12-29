; Copying enemy tiles for the picture chip: 32 bytes, once or twice in a picture. Same result, 3 cycles less a byte
.ifndef NO_ROWS
  upto $DAFD
  ldy #0
: lda ($D2),y
  sta $05C0,x
  inx
  iny
  cpy #$20
  bne :-
  lda #0
  sta $07                   ; as the original leaves it
  fill $DB0E
.endif
