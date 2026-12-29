; Enhanced Plus, bank 13: the arrow to the next goal (docs/ARROW.md). Trial: Kazakh only.
; The code runs in the battery memory at $6800, because it is needed in every step and reads three banks; the title copies it there.
ARROW_CODE  = $6800
ARROW_TILE  = $58           ; 4 tiles: in the whole game only four sparks of a boss's object use them (docs/ARROW.md)
ARROW_X     = 40
ARROW_Y     = 23            ; sprites appear one line lower
  .include "arrowdata.inc"
  .include "spare13.s"
  upto $9F90
arrowPats:
  ARROW_PATTERNS
  .assert * <= $A340, error, "too many patterns"
  upto $A340
arrowShip:
  ARROW_SHIP
  .assert * <= $A380, error, "into a tile of the game"
  upto $A3C0
arrowTabs:
  ARROW_TABLES
  .assert * <= $A500, error, "into a tile of the game"
  upto $A540
arrowLoad:                  ; the title begins
  ldx #0
: lda arrowRom,x
  sta ARROW_CODE,x
  lda arrowRom+$100,x
  sta ARROW_CODE+$100,x
  lda arrowRom+$200,x
  sta ARROW_CODE+$200,x
  inx
  bne :-
  stx arrowTiles
  dex
  stx arrowDir
  stx arrowShown
  rts
arrowRom:
  .org ARROW_CODE
arrowStep:                  ; at the end of every step of a game that is saved
  lda $46
  and #8
  beq :+
  lda $04A0
  beq @play
: jmp @lost
@play:
  lda $EB                   ; the last load of tiles: one of the game over ours? (Ours have $40 more in the address, which the
  cmp #>(ARROW_TILE*16)     ; picture chip ignores.) Then the arrow is loaded again
  bne @ours
  lda $EA
  sbc #<(ARROW_TILE*16)-63  ; carry is set
  cmp #127
  bcs @ours
  lda #0
  sta arrowTiles
  lda #$FF
  sta arrowShown
@ours:
  lda $FF                   ; speech, a change of rooms
  ora $0524
  bne @noArrow
  ldy arrowDir
  bpl @known
@noArrow:
  jmp @think
@known:
  lda arrowShape,y
  cmp arrowTiles
  beq @draw
  tax
  lda $51                   ; $05C0 also serves moving background pictures ($51) and the game own loads ($A0): the new shape
  ora $DE                   ; is only put there when nobody waits, no column or row is due and the step is in time, so that
  ora $DF                   ; the next interrupt takes it before the next step can write there
  bne @busy
  jsr $C91C                 ; rows and columns of the background waiting at $0134-$01B8
  bmi @busy
  lda $57
  bmi @busy
  lda $4B
  cmp $4C
  bne @busy
  lda $A0
  and #$10
  beq @load
@busy:
  ldy arrowShown            ; the old arrow stays
  bmi @noArrow
@draw:
  sty arrowShown
  lda $07F0                 ; the list of sprites is full: no arrow in this picture
  cmp #$F0
  bcc @think
  tya
  asl a
  asl a
  tax
  ldy #0
@sprite:
  lda arrowMap,x
  pha
  and #$C0
  ora #1                    ; palette: white and black
  sta $07F2,y
  pla
  and #3
  ora #ARROW_TILE
  sta $07F1,y
  lda arrowAt,y
  sta $07F0,y
  lda arrowAt+1,y
  sta $07F3,y
  inx
  iny
  iny
  iny
  iny
  cpy #16
  bne @sprite
  beq @think                ; always
@lost:                      ; picture off or a menu: other graphics may be loaded
  lda #0
  sta arrowTiles
  lda #$FF
  sta arrowShown
  bne @think                ; always
@load:                      ; another shape: by the game's own way, $05C0 goes to $EA/$EB in the next interrupt. No arrow in this picture
  stx arrowTiles
  lda arrowArtAt-1,x
  tax
  lda #<(ARROW_TILE*16)
  sta $EA
  lda #>(ARROW_TILE*16)+$40
  sta $EB
  ldy #0
: lda arrowArt,x
  sta $05C0,y
  inx
  iny
  cpy #64
  bne :-
  lda $A0
  ora #$10
  sta $A0
@think:
  lda $1F
  and #7
  beq :+
  rts
: ldx #<(visitEntry-1)      ; every 8th step: the room, for the map and for the direction
  jsr callSave
  lda place                 ; trial: Kazakh only
  beq :+
@toNone:
  jmp @none
:
  lda filesAnalysed
  eor #$FF
  and filesHeld
  and #$FC
  bne @ship                 ; a file to be analysed: back to the Blue Dragon
  lda #<(5-8)               ; the list of the pause menu (goal5.s)
  jsr $C12D
  ldy #0
@goal:
  lda goalList+1,y
  asl a
  rol a
  rol a
  and #3
  tax
  lda keysHeld,x
  and goalList,y
  beq @found
  iny
  iny
  bne @goal
@found:
  tya
  lsr a
  tay
  ldx arrowField,y          ; a goal in another country: to the ship too
  bpl @field
@ship:
  ldx #5
@field:
  lda #<(13-8)
  jsr $C12D
  lda fieldLo,x
  sta $00
  lda fieldHi,x
  sta $01
  lda hereRow
  asl a
  asl a
  asl a
  ora hereCol
  tay
  lda ($00),y               ; pattern of this room, 8 bytes
  ldx #0
  stx $01
  asl a
  rol $01
  asl a
  rol $01
  asl a
  rol $01
  adc #<arrowPats           ; carry is clear
  sta $00
  lda $01
  adc #>arrowPats
  sta $01
  lda hereY                 ; part of the room: 4 x (line / 60) + column / 64
  ldy #$FC
: iny
  iny
  iny
  iny
  sec
  sbc #60
  bcs :-
  sty $02
  lda hereX
  asl a
  rol a
  rol a
  and #3
  ora $02
  lsr a
  tay
  lda ($00),y
  bcs :+
  lsr a
  lsr a
  lsr a
  lsr a
: and #15
  cmp #15
  beq :+                    ; in the air over nothing: the last direction stays
  cmp #14
  bne @way
  lda #$FF                  ; no way known from here: no arrow
@way:
  cmp arrowNext             ; turns only when the direction is the same twice: no flicker at the edge of a part
  sta arrowNext
  bne :+
  sta arrowDir
: lda $5E
  jmp $C12D
@none:
  lda #$FF
  sta arrowDir
  rts
arrowField: .byte 0, 1, $FF, $FF, 2, $FF, $FF, 3, $FF, 4, $FF, $FF, $FF, $FF     ; goal -> table
fieldLo: .byte <arrowTabs, <(arrowTabs+64), <(arrowTabs+128), <(arrowTabs+192), <(arrowTabs+256), <arrowShip
fieldHi: .byte >arrowTabs, >(arrowTabs+64), >(arrowTabs+128), >(arrowTabs+192), >(arrowTabs+256), >arrowShip
arrowAt:                    ; line and column, in the places of the sprite list
  .byte ARROW_Y, ARROW_X, 0, 0,  ARROW_Y, ARROW_X+8, 0, 0,  ARROW_Y+8, ARROW_X, 0, 0,  ARROW_Y+8, ARROW_X+8
arrowShape: .byte 1, 3, 2, 3, 1, 3, 2, 3        ; per direction
arrowArtAt: .byte 0, 64, 128
arrowMap:
  ARROW_MAP
arrowArt:
  ARROW_ART
arrowEnd:
  .assert arrowEnd - ARROW_CODE <= $300, error, "more than three pages"
  .org arrowRom + (arrowEnd - ARROW_CODE)
  .assert * <= $A800, error, "into the game's graphics"
