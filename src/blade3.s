; The blade among the sprites (bank 3, unused end of the bank).
; The NES shows 8 sprites on a line. A swing needs 8 by itself, 11 while ducking, and the original drew the blade
; before Strider's body and the enemies last: his legs were cut and the enemy he hit was not shown.
; Now his body is always first, and blade and enemies take turns to be next.
.ifndef NO_BLADE
  upto $BEE1
bladeSort:                  ; X = first sprite of Strider in the list, $F4 = end of the list
  ldy #0
  sty bladeCount
  ldy $F4
  sty $01                   ; start of the blade so far (it is collected at the end)
@scan:
  cpx $01
  bcs @sorted
  lda $0701,x                 ; tiles 38, 39, 3A, 3F are the blade
  cmp #$3F
  beq @last
  cmp #$38
  bcc @next
  cmp #$3B
  bcs @next
@last:                      ; the last sprite that is not blade changes places with this one
  ldy $01
  dey
  dey
  dey
  dey
  sty $01
  cpx $01
  beq @sorted
  lda $0701,y
  jsr isBladeTile
  bcs @last
  stx $02
  lda #4
  sta $03
@swap:
  lda $0700,x
  pha
  lda $0700,y
  sta $0700,x
  pla
  sta $0700,y
  inx
  iny
  dec $03
  bne @swap
  ldx $02
@next:
  inx
  inx
  inx
  inx
  bne @scan
@sorted:
  lda $4C
  lsr a
  bcs @out                  ; this picture: blade before the enemies
  ldx $01                   ; the next one: after them. appendBlade puts it back at the end of the list
  ldy #0
@keep:
  cpx $F4
  beq @kept
  lda $0700,x
  sta bladeSprites,y
  inx
  iny
  bne @keep
@kept:
  sty bladeCount
  lda $01
  sta $F4
@out:
  rts
isBlade:
  lda $0701,x
isBladeTile:                ; carry set: tiles 38, 39, 3A, 3F
  cmp #$3F
  beq @yes
  cmp #$38
  bcc @no
  cmp #$3B
  bcs @no
  sec
@yes:
  rts
@no:
  clc
  rts
.ifdef PLUS                  ; names on the map page (map5.s); the last letter has bit 7
.macro NAME text
  .repeat .strlen(text) - 1, i
    .byte .strat(text, i)
  .endrep
  .byte .strat(text, .strlen(text) - 1) | $80
.endmacro
names:
nKazakh: NAME "KAZAKH"
nChina:  NAME "CHINA"
nAfrica: NAME "AFRICA"
nLos:    NAME "LOS ANGELES"
nRed:    NAME "RED DRAGON"
nJapan:  NAME "JAPAN"
nAustralia: NAME "AUSTRALIA"
nEgypt:  NAME "EGYPT"
.endif
  fill $BFE0
.endif
