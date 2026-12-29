; Bank 5, both versions: the next goal in the pause menu. The order and the places follow from the game's own data: what each stage
; needs was worked out with every wall, door and passage (docs/ROUTES.md)
.macro LAST text            ; letters, the last one with bit 7
  .repeat .strlen(text) - 1, i
    .byte .strat(text, i)
  .endrep
  .byte .strat(text, .strlen(text) - 1) | $80
.endmacro
goalNumber = $0B
goalWhat   = $0C
goalText:
  lda filesAnalysed         ; a file that is not analysed yet?
  eor #$FF
  and filesHeld
  and #$FC
  bne @analyse
  ldy #0
@next:
  lda goalList,y            ; the last one is never held
  sta goalNumber
  lda goalList+1,y          ; bits 7, 6: keys, skills or files; 5 to 3: place; 2 to 0: thing
  asl a
  rol a
  rol a
  and #3
  tax
  lda keysHeld,x
  and goalNumber
  beq @found
  iny
  iny
  bne @next
@analyse:
  sta goalNumber
  ldx #gBlue-goalWords
  jsr goalLine1
  ldx #gAnalyse-goalWords
  jsr goalLine2
  ldx #gFile-goalWords
  jsr goalWord
  jmp goalDigit
@found:
  lda goalList+1,y
  sta goalWhat
  ldx #gTo-goalWords
  jsr goalLine1
  lda goalWhat
  lsr a
  lsr a
  lsr a
  and #7
  tay
  ldx goalPlaces,y
  jsr goalWord
  lda goalWhat
  and #7
  sta goalWhat
  tay
  ldx goalThings,y
  jsr goalLine2
  lda goalWhat
  cmp #2                    ; only files and keys have numbers
  bcs goalDone
goalDigit:                  ; bit 7 = 1, bit 6 = 2 ...
  ldx #$B0
: inx
  asl goalNumber
  bcc :-
  stx $2007
goalDone:
  rts
goalLine1:
  lda #$83
  bne :+
goalLine2:
  lda #$A3
: bit $2002
  ldy #$21
  sty $2006
  sta $2006
goalWord:                   ; X = word
  lda goalWords,x
  php
  ora #$80
  sta $2007
  inx
  plp
  bpl goalWord
  rts
FILE_ = 2<<6
KEY_  = 0<<6 | 1
BOOTS_ = 1<<6
goalList:
  .byte $80, FILE_  | 0<<3          ; Kazakh, files 1 and 2
  .byte $40, FILE_  | 0<<3
  .byte $80, BOOTS_ | 1<<3 | 2      ; Egypt: key 2 lies behind water
  .byte $40, KEY_   | 1<<3
  .byte $20, FILE_  | 0<<3          ; Kazakh, behind key 2
  .byte $10, FILE_  | 2<<3          ; Japan
  .byte $40, BOOTS_ | 3<<3 | 3      ; China: Kazakh's roof needs the magnet boots
  .byte $10, KEY_   | 0<<3
  .byte $20, KEY_   | 3<<3          ; China, behind key 4
  .byte $08, FILE_  | 0<<3          ; Kazakh, behind key 3
  .byte $04, FILE_  | 4<<3          ; Africa
  .byte $08, KEY_   | 5<<3          ; Los Angeles, second part
  .byte $01, 0<<6 | 6<<3 | 4        ; Australia, behind key 5
  .byte $10, BOOTS_ | 7<<3 | 5      ; a bit no boots have: the Red Dragon
goalPlaces: .byte gKazakh-goalWords, gEgypt-goalWords, gJapan-goalWords, gChina-goalWords, gAfrica-goalWords, gLos-goalWords, gAustralia-goalWords, gRed-goalWords
goalThings: .byte gFile-goalWords, gKey-goalWords, gAqua-goalWords, gMagnet-goalWords, gMatic-goalWords, gNone-goalWords
goalWords:
gTo:     LAST "TO "
gKazakh: LAST "KAZAKH"
gEgypt:  LAST "EGYPT"
gJapan:  LAST "JAPAN"
gChina:  LAST "CHINA"
gAfrica: LAST "AFRICA"
gLos:    LAST "LOS ANGELES"
gAustralia: LAST "AUSTRALIA"
gRed:    LAST "RED DRAGON"
gBlue:   LAST "BLUE DRAGON"
gAnalyse: LAST "ANALYZE "
gFile:   LAST "FILE "
gKey:    LAST "KEY "
gAqua:   LAST "AQUA BOOTS"
gMagnet: LAST "MAGNET BOOTS"
gMatic:  LAST "MATIC"
gNone:   .byte $A0
