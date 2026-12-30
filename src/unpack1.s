; Enhanced Plus: unpacks the arrow's directions, once, from five places of the ROM to $6C00 (tools/routes/arrows.py packs them). Runs at $6200,
; where the map page is copied later; the interrupt is off meanwhile. About a second, only at the first start (arrowCheck in arrow13.s).
; Bits, highest first. Table entry: 0 as in the table before, 10 the next new number, 110 as the room before, 111 + 7 bits.
; Drawing: 192 bytes as they are. Pattern, 16 parts: a = left, b = above (15 at the edge): 0 a, 1 (0 b, 1) + 3 bits, where a means 15; without the bit for b if a = b
UNPACK   = $6200
UNPACK_AT3 = UNPACK+$148
upNib    = $63E0            ; 16 parts of a pattern
upSrc    = $00              ; $00-$0E: work space of the game's routines, nothing is kept there at the title
upOut    = $02
upPrev   = $04
upBuf    = $06
upVal    = $07
upCount  = $08
upRoom   = $09
upA      = $0A              ; next new number, or left
upB      = $0B              ; last number, or above
upLow    = $0C
upPart   = $0E
.macro UNPACK_1
unpackRom1:
  .org UNPACK
  lda $45
  pha
  jsr $C517                 ; interrupt off
  lda #0
  sta arrowMark
  lda #<ARROW_TABS
  sta upOut
  lda #>ARROW_TABS
  sta upOut+1
  lda #$80
  sta upBuf
  ldy #$FF
  sty upPart
  jsr upNext
  ldx #0
@set:                       ; the tables of a stage
  lda upTables,x
  beq upDrawing
  sta upLow
  lda #0
  sta upA
@table:
  lda #0
  sta upB
  sta upRoom
@room:
  jsr upBit
  bcc @same
  jsr upBit
  bcc @new
  jsr upBit
  bcc @left
  ldy #7
  jsr upBits
  bpl @put                  ; always
@new:
  lda upA
  bpl @put
@left:
  lda upB
  bpl @put
@same:
  ldy upRoom
  lda (upPrev),y
@put:
  sta upB
  cmp upA
  bne :+
  inc upA
: ldy upRoom
  sta (upOut),y
  iny
  sty upRoom
  cpy #64
  bne @room
  lda upOut+1
  sta upPrev+1
  lda upOut
  sta upPrev
  clc
  adc #64
  sta upOut
  bcc :+
  inc upOut+1
: dec upLow
  bne @table
  inx
  bne @set                  ; always
upTables:
  ARROW_SETS
  .byte 0
upDrawing:
  ldx #192
: ldy #8
  jsr upBits
  ldy #0
  sta (upOut),y
  inc upOut
  bne :+
  inc upOut+1
: dex
  bne :--
  jmp upPatterns
unpackEnd1:
  .assert unpackEnd1 - UNPACK <= $100, error, "first part too long"
  .org unpackRom1 + (unpackEnd1 - UNPACK)
.endmacro
.macro UNPACK_2
unpackRom2:
  .org UNPACK+$100
upBit:                      ; carry; X stays
  asl upBuf
  bne @done
  ldy #0
  lda (upSrc),y
  sec
  rol a
  sta upBuf
  php
  inc upSrc
  bne :+
  inc upSrc+1
: ldy upPart
  lda upSrc
  cmp upEndLo,y
  bne :+
  lda upSrc+1
  cmp upEndHi,y
  bne :+
  jsr upNext
: plp
@done:
  rts
upBits:                     ; Y bits to A; X stays
  sty upCount
  lda #0
  sta upVal
: jsr upBit
  rol upVal
  dec upCount
  bne :-
  lda upVal
  rts
upEndLo: .byte <$A380, <$A500, <$B800, <$8E90, 0
upEndHi: .byte >$A380, >$A500, >$B800, >$8E90, 0
unpackEnd2:
  .assert unpackEnd2 <= UNPACK_AT3, error, "second part too long"
  .org unpackRom2 + (unpackEnd2 - UNPACK - $100)
.endmacro
.macro UNPACK_3
unpackRom3:
  .org UNPACK_AT3
upNext:                     ; the next part of the packed data
  inc upPart
  ldy upPart
  lda upLo,y
  sta upSrc
  lda upHi,y
  sta upSrc+1
  lda upBank,y
  jmp $C12D
upLo:    .byte <arrowPack0, <arrowPack1, <arrowPack2, <arrowPack3, <arrowPack4
upHi:    .byte >arrowPack0, >arrowPack1, >arrowPack2, >arrowPack3, >arrowPack4
upBank:  .byte <(13-8), <(13-8), <(12-8), <(8-8), <(3-8)
upPatterns:
@pattern:
  ldx #0
@part:
  ldy #15
  txa
  and #3
  beq :+
  ldy upNib-1,x
: sty upA
  ldy #15
  cpx #4
  bcc :+
  ldy upNib-4,x
: sty upB
  jsr upBit
  lda upA
  bcc @store
  cmp upB
  beq @turn
  jsr upBit
  lda upB
  bcc @store
@turn:
  ldy #3
  jsr upBits
  cmp upA
  bne @store
  lda #15
@store:
  sta upNib,x
  inx
  cpx #16
  bne @part
  ldx #0
  ldy #0
: lda upNib,x
  asl a
  asl a
  asl a
  asl a
  ora upNib+1,x
  sta (upOut),y
  inx
  inx
  iny
  cpy #8
  bne :-
  tya
  clc
  adc upOut
  sta upOut
  bcc :+
  inc upOut+1
: cmp #<ARROW_END
  bne @pattern
  ldx upOut+1
  cpx #>ARROW_END
  bne @pattern
  lda #ARROW_MARK
  sta arrowMark
  pla
  sta $45
  sta $2000
  rts
unpackEnd3:
  .assert unpackEnd3 <= upNib, error, "third part too long"
  .org unpackRom3 + (unpackEnd3 - UNPACK_AT3)
.endmacro
