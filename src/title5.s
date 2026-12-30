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
  rts
