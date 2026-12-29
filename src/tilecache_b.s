; The pictures of objects: six routines that differed only in the table (the original had six copies). The entries stay
; where they are, other banks use them; the space between them holds parts of the tile look-up
.ifndef NO_CACHE
  upto $E836
  jmp picture80
  upto $E871
  pha                       ; tables at $8602
  lda #$86
pictureFA:
  ldy #2
  sty $07
  ldy #$FA
pictureAny:
  sta $08
  tya
  jsr $C04E
  pla
  asl a
  bcc :+
  inc $08
: tay
  lda ($07),y
  pha
  iny
  lda ($07),y
  jmp $E92E
  fill $E891
  pha                       ; $8802
  lda #$88
  bne pictureFA
lookCell:
  lda $07
  lsr a
  lsr a
  lsr a
  and #2
  tay
  lda $09
  and #$10
  beq :+
  iny
: lda ($00),y               ; 16 px tile
  tax
  lda $0600,x               ; its type
  asl a
  tay
  jmp lookCell2
  fill $E8B1
  pha                       ; $8800 in bank $05
  lda #$88
  ldy #0
  sty $07
  ldy #$05
  jmp pictureAny
setTile:                    ; the level loader writes a tile type: forget what was remembered
  sta $0600,x
  jsr forgetTiles
  ldx $C8                   ; X as in the original
  rts
forgetTiles:
  ldx #15
  lda #$FF
: sta tileTagA,x
  dex
  bpl :-
  rts
  fill $E8D1
  pha                       ; $8202
  lda #$82
  bne pictureFA
picture84:
  pha
  lda #$84
  bne pictureFA
picture80:
  pha
  lda #$80
  bne pictureFA
lookKey:                    ; A = page row. A level is 8 pages wide and up to 10 high
  sta $01
  cmp #16
  bcs @outside
  lda $0A
  cmp #8
  bcs @outside
  lda $07
  lsr a
  and #$0C
  sta $02
  lda $09
  lsr a
  lsr a
  lsr a
  eor $02
  and #$0F
  tax
  lda $07
  and #$F8
  ora $0A
  cmp tileTagA,x
  bne @new
  lda $09                   ; pixel & $F8, row & 7
  eor $01
  and #$F8
  eor $01
  cmp tileTagB,x
  bne @new
  lda $01                   ; rows 8 to 15 are marked in bit 7 of the shape
  and #8
  beq :+
  lda #$80
: eor tileShape,x           ; leaves the shape alone if the mark is right
  bmi @new
  sta $02
  jmp lookHit
@new:
  jmp lookNew
@outside:
  jmp lookOutside
  fill $E92E
.endif
