; Enhanced Plus, bank 5: the map page of the pause menu (docs/MAP.md)
; A room is one screen, 16 x 15 tiles of 16 px, and becomes 16 x 16 pixels. Only visited rooms are drawn, from the
; stage's own map; which tiles are walls comes from tools/mapsets.py.
  upto $A530
other:                      ; X = the slot's other copy
  lda recX
  eor #8
  sta recX
  tax
  rts
wipeOther:                  ; go to the other copy and make it invalid
  jsr other
  lda #0
  sta rec,x
  rts
active:                     ; something was pressed: a sound, and the demo waits again
  lda #0
  sta hold
  lda #2
  sta $04CE
  lda #$2B
  sta beep
  rts

placeOf: .byte 0, 7, 7, 1, 2, $FF, 8, 3, 4, 5, 6      ; stage -> place
slotAt:  .byte 0, VISIT_SIZE, VISIT_SIZE*2

visit:                      ; every 8th step: note the room Strider is in
  lda $46
  and #8
  beq @out
  lda $04A0                 ; a menu, speech, a change of rooms
  ora $FF
  ora $0524
  bne @out
  ldx $CB
  cpx #11
  bcs @out
  lda placeOf,x
  bmi @out
  sta place
  lda $053B                 ; camera + place on the screen
  clc
  adc $0508
  sta hereX
  lda $053C
  adc #0
  and #7
  sta hereCol
  lda $050B                 ; the body, not the soles
  sec
  sbc #8
  clc
  adc $053E
  ldx $053F
  bcs @next
  cmp #240                  ; a room has 240 lines
  bcc @here
@next:
  adc #15                   ; carry is set: 16 more
  inx
@here:
  stx hereRow
  sta hereY
  lda place
  cpx #8
  bcc :+
  bne @out
  cmp #7                    ; only Egypt has a 9th row
  bne @out
: ldx slotSel
  asl a
  asl a
  asl a
  cmp #64                   ; the Red Dragon's 8 bytes come after Egypt's 9: 1 more
  adc slotAt,x
  sta visitBase
  clc
  adc hereRow
  tax
  ldy hereCol
  lda bitsOf8,y
  ora visits,x
  sta visits,x
@out:
  rts
inMenu:                     ; every step of the pause menu's own loop. X = 1: open the map
  lda $54
  and #$10
  bne openMap
  tay                       ; 0
  jsr sendText              ; Only here: while the menu loads, the loader uses the same way
  ldx #0
  rts
bitsOf8: .byte $80, $40, $20, $10, $08, $04, $02, $01
hint: .byte "START: MAP"
hintOn:                     ; in the map page only the letters from $80 on are loaded
  .repeat 10, i
    .byte .strat("ARROW ON  ", i) | $80
  .endrep
hintOff:
  .repeat 10, i
    .byte .strat("ARROW OFF ", i) | $80
  .endrep
hintEnd:
textTo:   .byte <HINT_AT, $4B, $4B
textLast: .byte hintOn-hint-1, hintOff-hint-1, hintEnd-hint-1

openMap:                    ; Start was pressed in the menu
  ldx #0
  stx $51
: lda mapCode,x
  sta MAP_CODE,x
  lda mapCode+$100,x
  sta MAP_CODE+$100,x
  lda mapCode+$200,x
  sta MAP_CODE+$200,x
  lda mapCode+$300,x
  sta MAP_CODE+$300,x
  inx
  bne :-
  inx
  rts

  .include "title5.s"
  .assert * <= $A800, error, "into the data of the next stage"
  upto $B300                ; behind the data of stages 5 and 7 (they end at $B159)
mapCode:
  .org MAP_CODE
solid   = $6600             ; 128: the walls of both tile sets
roomPix = $6680             ; 32: left column of 16 bytes, right column
attrs   = $66C0             ; 64
room    = $6040             ; row x 8 + column
P       = $00               ; the room's blocks
Q       = $04               ; one block
setAdd  = $06               ; 0 or 64: which tile set
rowA    = $08               ; 2 bytes each: two lines of the picture
rowB    = $0A
cntB    = $0C
idxB    = $0D
lineB   = $0E
tmp     = $0F

mapMain:                    ; a task of the game like the menu itself: it gives the time back with $C023
  lda #$2B
  jsr $C037
  jsr $B465                 ; picture and picture interrupt off
  jsr $C03D
  jsr $C046
  lda #$3F
  ldx #0
  jsr vaddr
: lda colours,x
  sta $2007
  inx
  cpx #16
  bne :-
  lda #<(3-8)               ; the names are in bank 3
  jsr $C12D
  ldx place
  ldy nameAt,x
  lda nameCol,x
  tax
  lda #$20
  jsr vaddr
: lda names,y
  php
  ora #$80
  sta $2007
  iny
  plp                       ; the last letter has bit 7
  bpl :-
  lda #<(9-8)               ; the walls in bank 9
  jsr $C12D
  ldy place
  ldx setA,y
  ldy #0
  jsr spread
  ldy place
  ldx setB,y
  ldy #64
  jsr spread
  lda $5E
  jsr $C12D
  ldx #63                   ; the first rows are white text
@attr:
  lda #0
  cpx #8
  bcc @white
  cpx #48                   ; and the line about the arrow
  bcc :+
@white:
  lda #$AA
: sta attrs,x
  dex
  bpl @attr
  lda #0
  sta room
@room:
  jsr visited
  beq @next
  jsr $C040
  jsr shrink
  jsr draw
  lda $5E                   ; the game goes on in the menu's bank
  jsr $C12D
  jsr $C023
@next:
  inc room
  lda room
  cmp #64
  bcc @room
  ldx place
  cpx #7
  bne :+
  cmp #72
  bcc @room
: jsr $C040
  lda #$23
  ldx #$C0
  jsr vaddr
  ldx #0
: lda attrs,x
  sta $2007
  inx
  cpx #64
  bne :-
  lda #$1E
  sta $46
@show:
  jsr $C023
  lda hereCol               ; the arrow points at Strider, blinking
  asl a
  asl a
  asl a
  asl a
  sta tmp
  lda hereX
  lsr a
  lsr a
  lsr a
  lsr a
  ora tmp
  clc
  adc #64-3
  sta $07FB
  lda hereRow
  asl a
  asl a
  asl a
  asl a
  sta tmp
  lda hereY
  lsr a
  lsr a
  lsr a
  lsr a
  ora tmp
  clc
  adc #48-7
  sta $07F8
  lda $4B
  and #$10
  beq :+
  lda #$F8
  sta $07F8
: lda #$2C
  sta $07F9
  lda #2
  sta $07FA
  lda $54                   ; up or down: the arrow on or off
  and #$0C
  beq :+
  lda arrowOff
  eor #1
  sta arrowOff
  lda #$2B
  jsr $C037
: ldy arrowOff
  iny
  ldx #<(textEntry-1)
  jsr callSave
  lda $54
  and #$F0
  beq @show
  lda #<(1-8)
  jsr $C04E
  jsr $B465
  jsr $C03D
  jsr $C046
  jmp $A6D2                 ; the menu draws itself again

vaddr:
  bit $2002
  sta $2006
  stx $2006
  rts
visited:                    ; Z clear: `room` has been visited
  lda room
  pha
  lsr a
  lsr a
  lsr a
  clc
  adc visitBase
  tax
  pla
  and #7
  tay
  lda visits,x
  and bitOf,y
  rts
spread:                     ; 64 bits from X on -> 64 bytes from Y on, $80 = wall
  lda setKazakh,x
  sta tmp
@bit:
  lda #0
  asl tmp
  ror a
  sta solid,y
  iny
  tya
  and #7
  bne @bit
  inx
  tya
  and #$3F
  bne spread
  rts

shrink:                     ; `room` -> roomPix
  jsr $C92A                 ; the bank with the stage's map
  jsr $C12D
  ldy room
  lda ($A7),y
  ldx #0
  stx P
  lsr a
  ror P
  lsr a
  ror P
  tax
  lda P
  clc
  adc $CE
  sta P
  txa
  adc $CF
  sta P+1
  lda room                  ; the second tile set here?
  pha
  lsr a
  lsr a
  lsr a
  ldx place
  clc
  adc altAt,x
  tax
  pla
  and #7
  tay
  lda altRows,x
  and bitOf,y
  beq :+
  lda #64
: sta setAdd
  lda #0
  sta idxB
  sta lineB
@line:                      ; 8 blocks make two lines
  lda #8
  sta cntB
@block:
  ldy idxB
  inc idxB
  ldx #0
  stx Q+1
  lda (P),y
  sta tmp                   ; x 5
  asl a
  rol Q+1
  asl a
  rol Q+1
  clc
  adc tmp
  bcc :+
  inc Q+1
  clc
: adc $CC
  sta Q
  lda Q+1
  adc $CD
  sta Q+1
  ldy #0
@upper:
  jsr wall
  rol rowA+1
  rol rowA
  cpy #2
  bne @upper
@lower:
  jsr wall
  rol rowB+1
  rol rowB
  cpy #4
  bne @lower
  dec cntB
  bne @block
  ldx lineB
  lda rowA
  sta roomPix,x
  lda rowA+1
  sta roomPix+16,x
  lda rowB
  sta roomPix+1,x
  lda rowB+1
  sta roomPix+17,x
  inx
  inx
  stx lineB
  cpx #16
  bcc @line
  lda roomPix+14            ; a room has only 15 lines: the last one twice
  sta roomPix+15
  lda roomPix+30
  sta roomPix+31
  rts
wall:                       ; carry = tile Y of the block is a wall
  lda (Q),y
  iny
  ora setAdd
  tax
  lda solid,x
  asl a
  rts

draw:                       ; roomPix -> tiles, screen, colours
  lda room                  ; two rooms share four tiles, one in each bit plane
  and #6
  asl a
  asl a
  asl a
  asl a
  asl a
  sta P                     ; $1000 + (room & $FE) x 32 + plane x 8
  lda room
  lsr a
  lsr a
  lsr a
  sta Q                     ; row
  ora #$10
  sta P+1
  lda room
  and #1
  sta Q+1                   ; plane
  beq :+
  lda #8
: ora P
  sta P
  ldy #0
@quarter:
  lda P+1
  ldx P
  jsr vaddr
  ldx fromPix,y
  lda #8
  sta cntB
: lda roomPix,x
  sta $2007
  inx
  dec cntB
  bne :-
  lda P
  clc
  adc #16
  sta P
  iny
  cpy #4
  bne @quarter
  lda Q                     ; screen: $20C8 + row x 64 + column x 2
  lsr a
  lsr a
  ora #$20
  sta P+1
  lda Q
  and #3
  lsr a
  ror a
  ror a
  sta P
  lda room
  and #7
  asl a
  adc P
  adc #$C8
  tax
  bcc :+
  inc P+1
: lda room                  ; the four tiles
  and #$FE
  asl a
  tay
  lda P+1
  jsr vaddr
  sty $2007
  iny
  sty $2007
  txa
  clc
  adc #32
  tax
  lda P+1
  adc #0
  jsr vaddr
  iny
  sty $2007
  iny
  sty $2007
  lda hereRow               ; palette: the bit plane, 2 more for the room Strider is in
  asl a
  asl a
  asl a
  ora hereCol
  ldx Q+1
  cmp room
  bne :+
  inx
  inx
: stx tmp
  lda room                  ; its place in the colour table
  lsr a
  bcc :+
  asl tmp
  asl tmp
: lda Q
  lsr a
  bcs :+
  asl tmp
  asl tmp
  asl tmp
  asl tmp
: lda Q
  clc
  adc #3
  lsr a
  asl a
  asl a
  asl a
  sta P
  lda room
  and #7
  lsr a
  clc
  adc P
  adc #2
  tax
  lda attrs,x
  ora tmp
  sta attrs,x
  rts

fromPix: .byte 0, 16, 8, 24
bitOf:   .byte $80, $40, $20, $10, $08, $04, $02, $01
colours: .byte $0F, $21, $0F, $21,  $0F, $0F, $21, $21,  $0F, $30, $0F, $30,  $0F, $0F, $30, $30
; the rooms that use a place's second tile set, one byte per row. Kazakh, Africa and Egypt share the zeros
altRows: .byte $FF, $FF, $FF, $03, $03, $03, 0, 0
altAfrica: .byte $FC, $FC, $FC
altEgypt: .byte 0, 0, 0, 0, 0, 0, 0, 0, $FF
altAt:   .byte 0, altEgypt-altRows, altAfrica-altRows, altEgypt-altRows, altEgypt-altRows, altEgypt-altRows, altEgypt-altRows, altEgypt-altRows, altEgypt-altRows
; Kazakh, China, Africa, Los Angeles, its second half, Japan, Australia, Egypt, Red Dragon
setA:    .byte 0, setChina-setKazakh, setAfrica-setKazakh, setLosAngeles-setKazakh, setLosAngeles2-setKazakh, setJapan-setKazakh, setAustralia-setKazakh, setEgypt-setKazakh, setRedDragon-setKazakh
setB:    .byte setKazakh2-setKazakh, 0, setAfrica2-setKazakh, 0, 0, 0, 0, setEgypt2-setKazakh, 0
nameAt:  .byte nKazakh-names, nChina-names, nAfrica-names, nLos-names, nLos-names, nJapan-names, nAustralia-names, nEgypt-names, nRed-names
nameCol: .byte $60+13, $60+14, $60+13, $60+10, $60+10, $60+13, $60+11, $60+13, $60+11
  .assert * <= $6600, error, "the map code is too long"
mapEnd:
  .org mapCode + (mapEnd - MAP_CODE)
  upto $B680                ; behind the data of stages 5 and 7
; two routines of the slots, here because of the room
clearVisits:                ; the chosen slot's rooms
  ldx slotSel
  ldy slotAt,x
  ldx #VISIT_SIZE-1
  lda #0
: sta visits,y
  iny
  dex
  bne :-
  lda #VISIT_MARK
  sta visits,y
  rts
checkVisits:                ; a slot written before there was a map
  ldx slotSel
  ldy slotAt,x
  lda visits+VISIT_SIZE-1,y
  cmp #VISIT_MARK
  bne clearVisits
  lda #1
  rts
sendText:                   ; Y = 0: the menu's hint, 1 and 2: the arrow is on, off. The picture interrupt writes it
  lda textTo,y
  sta $4D
  lda #$23
  sta $4E
  ldx textLast,y
  ldy #10
: lda hint,x
  sta slotText-1,y
  dex
  dey
  bne :-
  lda #<slotText
  sta $4F
  lda #>slotText
  sta $50
  lda #10
  sta $51
  rts
  .assert * <= $B84E, error, "into a map"
