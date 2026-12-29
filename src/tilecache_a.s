; Tile look-up with a memory of the last cells (fixed bank). Strider and the enemies ask for the same few cells in every
; frame. A cell's shape can only change when the level loader runs, and that clears the memory (forgetTiles).
; Slot = (row x 4) xor column, & 15. Tags: line & $F8 | page column, pixel & $F8 | page row.
.ifndef NO_CACHE
  upto $DD82
  jsr setTile
  upto $DEC5
tileLook:                   ; X = object for the enemies, as in the original
  lda $F2
  cmp #2
  bne @player
  lda $0208,x
  sta $09
  lda $0209,x
  sta $0A
  lda $020B,x
  sta $07
  lda $020C,x
  jmp lookKey
@player:
  ldy #8
  lda ($F1),y
  clc
  adc $053B
  sta $09
  lda $053C
  adc #0
  and #7
  sta $0A
  ldy #$0B
  lda ($F1),y
  clc
  adc $053E
  bcs :+
  cmp #$F0
  bcc :++
: adc #$0F                  ; a page has 240 lines (carry is set)
  sec
: sta $07
  lda $053F
  adc #0
  jmp lookKey
.ifndef NO_SHOWN
stepEnd:                      ; the main loop, a step is finished
  jsr keepCam
.ifdef PLUS
  jsr checkSave
.endif
  lda #$05                  ; bank 13
  jsr $C18A
  jmp spareMake
.endif
  fill $DF1E

.endif
.ifndef NO_CACHE
  upto $DFB8
  jmp tileLook
lookMap:                    ; the look-up itself. $01 = page row, $0A = page column, $07 = line, $09 = pixel
  stx $0518                 ; slot for the answer
  jsr mapBank
  lda $01
  asl a
  asl a
  asl a
  adc $0A
  tay
  lda ($A7),y               ; screen; its 64 blocks are at table + number x 64
  ldy #0
  sty $00
  lsr a
  ror $00
  lsr a
  ror $00
  sta $01
  lda $00
  clc
  adc $CE
  sta $00
  lda $01
  adc $CF
  sta $01
  lda $07
  lsr a
  lsr a
  and #$38
  sta $02
  lda $09
  asl a
  rol a
  rol a
  rol a
  and #7
  ora $02
  tay
  lda ($00),y               ; block; 5 bytes each
  ldy #0
  sty $02
  sta $00
  asl a
  rol $02
  asl a
  rol $02
  adc $00
  bcc :+
  inc $02
  clc
: adc $CC
  sta $00
  lda $02
  adc $CD
  sta $01
  jmp lookCell
stageStart:
  ldx #15                   ; scroll steps left over from the last scene would shift the rows for the whole stage
  lda #0                    ; (in the original this is the strip of garbage right from the start)
: sta $056E,x
  dex
  bpl :-
  jmp forgetTiles
.ifndef NO_SHOWN
showNow:                      ; the scroll position is set outside the interrupt
  txa
  pha
  jsr keepCam
  jmp showNow2
.endif
  fill $E030
.endif
