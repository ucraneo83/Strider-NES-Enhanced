; Speed, fixed bank: drawing sprites

; --- drawing a grid of sprites. The place on the screen goes on in steps of 8 instead of being worked out again for
; every sprite, and the many empty places of a grid are found before anything is done for them.
; $0B place, line; $0C pixel; $0D last pixel of a row; $0E first; $10 step; $1B step from row to row; $01 colours
.ifndef NO_GRID
  upto $EEF0
  jsr gridStart               ; (rows.s, there was room)
  ldx $00
@sprite:
  lda ($07),y
  iny
  cmp #$FF
  beq @hole
  and #$DF
  clc
  adc $01
  eor $0F
  sta $0702,x
  lda ($07),y
  sta $0701,x
  lda $0B
  sta $0700,x
  lda $0C
  sta $0703,x
  iny
  inx
  inx
  inx
  inx
  inc $FD
  bit $FD                   ; 64: no more sprites
  bvs @done
@next:
  lda $0C
  cmp $0D
  beq @row
  clc
  adc $10
  sta $0C
  dec $09
  bne @sprite
@done:
  stx $00
  lda #7
  sta $01                   ; as the original leaves it
  jmp $EF66
@row:
  lda $0B
  clc
  adc $1B
  sta $0B
  lda $0E
  sta $0C
  dec $09
  bne @sprite
  beq @done
@hole:
  iny
  lda #$F0                  ; the next sprite uses the place
  sta $0700,x
  bne @next
lookStore:                  ; tile look-up: A = shape
  ldx $0518
  sta $02
  ora tileShape,x           ; keeps the mark of rows 8 to 15
  sta tileShape,x
  jmp lookHit               ; the rest is the same as for a remembered cell
.ifndef NO_SHOWN
lookOutside:                  ; tile look-up outside the level: never remembered
  ldx #16
  jmp lookMap
.endif
  fill $EF66
.else
; --- drawing a grid of sprites: X holds the place in sprite memory all the time
  upto $EEF0
  ldx $00
@sprite:
  lda $0B
  eor $12
  clc
  ldy #$0B
  adc ($F1),y
  sta $0700,x
  lda $0C
  eor $11
  clc
  ldy #$08
  adc ($F1),y
  sta $0703,x
  ldy $1B
  lda ($07),y
  iny
  cmp #$FF
  bne @tile
  iny                       ; a hole: the place is used by the next sprite
  sty $1B
  lda #$F0
  sta $0700,x
  bne @next
@tile:
  sty $1B
  and #$DF
  ldy #$0F
  clc
  adc ($F1),y
  eor $0F
  sta $0702,x
  ldy $1B
  lda ($07),y
  iny
  sty $1B
  sta $0701,x
  inx
  inx
  inx
  inx
  inc $FD
  lda $FD
  cmp #$40
  bcs @done
@next:
  lda $0C
  cmp $0D
  beq @row
  clc
  adc $10
  bcc @column
  bcs @column
@row:
  lda $0B
  clc
  adc #8
  sta $0B
  lda $0E
@column:
  sta $0C
  dec $09
  bne @sprite
@done:
  stx $00
  jmp $EF66
  fill $EF66
.endif

; --- drawing a list of sprites. The object's position and colours are fetched once, not for every sprite;
; $0B-$0D and $10 are free here: the grid routine above uses them for the same purpose
  upto $F005
  bne :+
  jsr $F079                 ; mirrored list; Y = 1
  lda ($07),y
: sta $09
  sty $10
  ldy #$0B
  lda ($F1),y
  sta $0B
  ldy #$08
  lda ($F1),y
  sta $0C
  ldy #$0F
  lda ($F1),y
  sta $0D
  ldy #0                    ; $0E: turns the places round for a picture facing the other way
  bit $0F
  bvc :+
  dey
: sty $0E
  ldy $10
  ldx $F4
@item:
  iny
  lda ($07),y
  cmp #$FE
  bcs @hidden
  eor $12                   ; carry is clear
  adc $0B
@y:
  sta $0700,x
  iny
  lda ($07),y
  eor $0E
  clc
  adc $0C
  sta $0703,x
  iny
  lda ($07),y
  and #$DF
  clc
  adc $0D
  eor $0F
  sta $0702,x
  iny
  lda ($07),y
  sta $0701,x
  inx
  inx
  inx
  inx
  inc $FD
  bit $FD                   ; 64: no more sprites
  bvs @last
  dec $09
  bne @item
  beq @last
@hidden:
  lda #$F0
  bne @y
@last:
  stx $F4
  fill $F071
