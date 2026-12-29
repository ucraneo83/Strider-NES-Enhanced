; Building a new row or column of the map, fixed bank. The original expanded the blocks of two screens for each half of
; the screen memory, used one of the two, and went through two buffers ($0104 and $0114, $0164 and $0174). Then it
; looked every block up again for its colours. Now the blocks go straight into the output, colours included.
; The result is the same byte for byte (test/rows.py).
.ifndef NO_ROWS
pStep    = $0104              ; from one block of the map to the next: 1 in a row, 8 in a column
pTile    = $0105              ; the first 16 px tile of the block that is needed
pTile2   = $0106              ; the second one
pSub     = $0107              ; 8 px tile in it
pCount   = $0125
pSub2    = $0126              ; what the neighbouring 8 px tile adds
blockCol = $0108              ; colours of the 8 blocks, every 4th byte; second half of the screen memory + $60

  upto $D7B2
  rts                         ; nothing to expand any more
.ifndef NO_GRID
gridStart:                    ; see speed_high.s
  ldy #$0B
  lda $0B
  eor $12
  clc
  adc ($F1),y
  sta $0B
  ldy #8
  lda $0D
  eor $11
  clc
  adc ($F1),y
  sta $0D
  lda $0E
  eor $11
  clc
  adc ($F1),y
  sta $0E
  lda $0C
  eor $11
  clc
  adc ($F1),y
  sta $0C
  lda $10
  eor $11
  sec
  sbc $11
  sta $10
  ldy #$0F
  lda ($F1),y
  sta $01
  ldy $1B                   ; place in the description; from here on $1B is the step from row to row
  lda #8
  eor $12                   ; upside down: -8
  sec
  sbc $12
  sta $1B
  rts
.endif
lookNew2:                     ; second part of lookNew, scroll15.s
  lda $09
  eor $01
  and #$F8
  eor $01
  sta tileTagB,x
  lda $01
  and #8                      ; rows 8 to 15
  asl a
  asl a
  asl a
  asl a
  jmp lookNew3                ; speed_low.s
  fill $D80D
  upto $D816
  rts
buildTiles:                   ; X = 0: first half ($0138), $60: second half ($0198)
  jsr $D938                   ; Y = first block in the screen
  sty $09
  lda $0517
  lsr a
  bcs tileColumn
  lda #1
  sta pStep
  lda $A5
  and #$10                    ; lower half of the block
  beq :+
  lda #2
: sta pTile
  ora #1
  sta pTile2
  lda $A5
  and #8
  beq :+
  lda #1
: sta pSub
  lda #2
  sta pSub2
  lda $0517
  bmi :+
  lda $0102,x                 ; down: the screen below
  bcc tileScreen                 ; always
: lda $0100,x
  bcc tileScreen                 ; always
tileColumn:
  lda #8
  sta pStep
  lda $A2
  and #$10
  beq :+
  lda #1
: sta pTile
  ora #2
  sta pTile2
  lda $A2
  and #8
  beq :+
  lda #2
: sta pSub
  lda #1
  sta pSub2
  lda $0101,x
tileScreen:
  stx $07
  jsr $D952                   ; $00/$01 = the 64 blocks of the screen
  ldx $07
  lda #8
  sta pCount
  lda ($00),y                 ; Y is still the first block
  eor #$FF
  sta $02                     ; the block before: none yet
tileBlock:
  ldy $09
  lda ($00),y
  cmp $02
  bne :+
  jmp sameBlock               ; scroll15b.s
: sta $02
  ldy #0
  sty $08
  asl a                       ; 5 bytes a block
  rol $08
  asl a
  rol $08
  adc $02
  bcc :+
  inc $08
  clc
: adc $CC
  sta $07
  lda $08
  adc $CD
  sta $08
  ldy pTile
  lda ($07),y
  asl a
  asl a
  ora pSub
  sta $0138,x
  ora pSub2
  sta $0139,x
  ldy pTile2
  lda ($07),y
  asl a
  asl a
  ora pSub
  sta $013A,x
  ora pSub2
  sta $013B,x
blockColour:
  ldy #4
  lda ($07),y
  sta blockCol,x
  inx
  inx
  inx
  inx
  lda $09
  clc
  adc pStep
  sta $09
  dec pCount
  bne tileBlock
  rts
allColours:                   ; colours of a whole screen ($B0/$B1): X = 0 to $0380, $40 to $03C0
  ldy #0
  lda ($B0),y
  eor #$FF
  sta $00                     ; the block before: none yet
@block:
  lda ($B0),y
  cmp $00
  beq @same                   ; often the same block again (sky, walls)
  sta $00
  ldy #0
  sty $08
  asl a
  rol $08
  asl a
  rol $08
  adc $00
  bcc :+
  inc $08
  clc
: adc $CC
  sta $07
  lda $08
  adc $CD
  sta $08
  ldy #4
  lda ($07),y
  sta $09
@same:
  lda $09
  sta $0380,x
  inx
  txa
  and #$3F
  tay
  bne @block
.ifndef NO_LAZY
  stx colsValid               ; X is $40 or $80; the zero flag stays set
.endif
  rts
  fill $D938

  upto $D973
rowColours:                   ; X = 0: $0680, $60: $06C0. The new row has the upper or the lower half of 8 colour bytes
  lda $0134,x
  beq @none                   ; no new row (end of the level): nothing new to colour
.ifndef NO_HALF
  lda $A5                     ; colours come in steps of 16 lines. While the first loaded row is the lower 8 lines of
  and #8                      ; such a step they stay those of the top of the screen
  beq @none
.endif
  stx $07
  jsr $D13B                   ; Y = first colour byte
  ldx $07
  beq :+
  tya
  ora #$40
  tay
: lda #$0F
  sta $00
  lda $A5
  and #$10
  beq :+
  lda #$F0
  sta $00
: cpx #0
  beq @byte
  lda $A5
  cmp #$E0
  bcc @byte
  lda #$FF                    ; the last colour row has one half only
  sta $00
@byte:                        ; old + ((old ^ new) & mask) by exclusive or
  lda blockCol,x
  eor $0680,y
  and $00
  eor $0680,y
  sta $0680,y
  iny
  inx
  inx
  inx
  inx
  tya
  and #7
  bne @byte
@none:
  rts
.endif
