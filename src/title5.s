  .include "goal5.s"
; Bank 5, both versions: the title begins. Called with the picture off
titleStart:
  ldx #2                    ; as the original at $C5E7
  stx $04CE
  ldx #0
  stx $04D4
  stx $04CD
  stx $04D0
  stx $0501
  stx $04D1
  stx $04D2
.ifdef PLUS
  stx saveSlot              ; nothing is saved until a game begins
  stx hold
  stx beep
  lda slotSel
  cmp #3
  bcc :+
  stx slotSel
:
.endif
; the ENHANCED ribbon under the logo (tools/ribbon.py): rows 14 and 15, columns 4 to 15, in the colours of STRIDER
  ldy #0
@piece:                     ; high and low byte of the place, number of bytes
  lda pieces,y
  beq @done
  bit $2002
  sta $2006
  lda pieces+1,y
  sta $2006
  lda pieces+2,y
  sta $00
  lda pieces+3,y            ; first value; the tile numbers count up, the colours stay
  iny
  iny
  iny
  iny
  ldx pieces-4,y
  cpx #$20
  bcc @pixels
@cells:
  sta $2007
  clc
  adc pieces,y              ; 1 or 0
  dec $00
  bne @cells
  iny
  bne @piece                ; always
@pixels:
  tax                       ; offset in the drawing; the second half needs the next page
@dot:
  lda pieces,y
  bne :+
  lda ribbonDots,x
  jmp :++
: lda ribbonDots+$E0,x
: sta $2007
  inx
  dec $00
  bne @dot
  iny
  bne @piece                ; always
@done:
  rts
pieces:
  .byte $17, $C0, 224, 0, 0             ; tiles $7C-$89
  .byte $1E, $30, 160, 0, 1             ; tiles $E3-$EC
  .byte $21, $C4, 12, $7C, 1            ; row 14
  .byte $21, $E4, 2, $88, 1             ; row 15
  .byte $21, $E6, 10, $E3, 1
  .byte $23, $D9, 3, $F0, 0             ; colours: the lower half of this row only
  .byte 0
