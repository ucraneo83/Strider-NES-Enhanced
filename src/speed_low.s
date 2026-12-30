; Speed, fixed bank, below $E6CA. Every routine gives the same results as the original;
; test/equal.py runs old and new side by side to prove it.

; --- sprites (see spriteCopy)
.ifndef NO_SPRITEFIX
; --- When a step takes longer than a picture, the original showed the new camera with the old sprites: the background ran
; ahead of everybody for one picture. Now the camera on the screen changes only together with the sprites (spriteCopy).
.ifndef NO_SHOWN
  upto $C01A
  jmp showNow
.endif
  upto $C10F
  jsr spriteCopy
  jmp $C119
  fill $C119
.endif

  upto $C144                ; power on, called once. The original never sets the register at $A000; its bit 4 would switch the
  lda #$0E                  ; cartridge's memory off
  ldx #5
: sta $8002
  lsr a
  dex
  bne :-
  ldx #5
: sta $A000                 ; A = 0
  dex
  bne :-
  rts
  fill $C15A

; --- controllers: the original read every pad twice, once per data line. Both lines come in one read
.ifndef NO_SHOWN
  upto $C15E
  jsr stepEnd
  upto $C312
  .word shownCam
  upto $C318
  .word shownCam + 3
  upto $C31E
  .word shownCam + 1
.endif
.ifndef NO_PAD2
  upto $C378
  rts                       ; the second pad is not used by the game: neither read nor compared
.endif
  upto $C386
  jsr $C332                 ; strobe; X = 0
@pad:
  ldy #8
@bit:
  lda $4016,x
  lsr a
  rol $07                   ; line 0
  lsr a
  rol $08                   ; line 1 (expansion port): wins if anything is pressed there
  dey
  bne @bit
  lda $08
  bne :+
  lda $07
: sta $47,x
.ifdef NO_PAD2
  inx
  cpx #2
  bne @pad
.endif
  rts
hideFour:                   ; Y = a multiple of 16
  lda #$F8
  sta $0700,y
  sta $0704,y
  sta $0708,y
  sta $070C,y
  tya
  clc
  adc #16
  tay
  bne hideFour
  jmp $C834
mapBank:                    ; bank with the stage map
  ldy $CB
  lda $CE19,y
  jmp $C83A                 ; sets $5E and switches
.ifndef NO_CACHE
mapChanged:                 ; another map without new tiles
  jsr forgetTiles
  jmp $CE9C
.endif
  fill $C3C6

.ifndef NO_SHOWN
  upto $C568
  jsr showNow
.endif
.ifdef PLUS
  .include "save15.s"
.else
  .include "title15.s"
.endif
; --- hide the unused sprites, four at a time
  upto $C81A
  bit $FD                   ; 64 or more drawn
  bvs $C834
  lda $FF
  bne $C834
.ifndef NO_BLADE
  jsr appendBlade
.else
  ldy $F4
.endif
: tya
  and #$0C
  beq :+
  jsr hideOne
  bne :-
  beq $C834
: jmp hideFour
  fill $C834

; --- building the next map column or row. The address of a 32 px block (its number x 5, plus the start of
; the table) is worked out in one go; the original did it in two routines with detours
.macro COPY block, target, step
  jsr block
  ldy #0
  lda $02
  beq :+
  iny
  .if step = 1
  iny
  .endif
: lda ($00),y
  sta target,x
  iny
  .if step = 2
  iny
  .endif
  inx
  lda ($00),y
  sta target,x
  inx
  rts
.endmacro
  .include "scroll15.s"
  .include "scroll15b.s"
.ifndef NO_ROWS
  .include "rows.s"
.else
  upto $D7F3                ; the callers
  jsr rowCopy1
  upto $D803
  jsr rowCopy1
  upto $D857
  jsr rowCopy2
  upto $D867
  jsr rowCopy2
  upto $D8BA
  jsr columnCopy1
  upto $D8CA
  jsr columnCopy1
  upto $D91D
  jsr columnCopy2
  upto $D92D
  jsr columnCopy2
  upto $D973
columnCopy1:
  COPY block1, $0114, 2
columnCopy2:
  COPY block2, $0174, 2
rowCopy1:
  COPY block1, $0114, 1
rowCopy2:
  COPY block2, $0174, 1
block2:                     ; the list for the other half is $60 further on
  lda $07
  clc
  adc #$60
  tay
  .byte $2C                 ; skips the next instruction
block1:
  ldy $07
  lda #0
  sta $01
  lda $0104,y
  asl a
  rol $01
  asl a
  rol $01                   ; carry is clear now: the number is below 256
  adc $0104,y
  bcc :+
  inc $01
  clc
: adc $CC
  sta $00
  lda $01
  adc $CD
  sta $01
  rts
.endif
.ifndef NO_COMBAT
swordBox:                   ; Y = size class x 2, X = extra height for the blade (0: a single point)
  txa
  clc
  adc $EADA,y
  sta $07                   ; height
  cpx #1
  lda $EADB,y
  bcc :+
  adc #7                    ; the blade is 8 px longer to both sides (carry is set)
: sta $08
  asl a
  sta $09                   ; width
  rts
.endif
.ifndef NO_BLADE
appendBlade:                ; the blade comes after the enemies in every other picture. Returns Y = end of the list
  ldx $F4
  ldy #0
@byte:
  tya                       ; only whole sprites, whatever bladeCount says: the loop that hides the rest
  and #3                    ; would never end otherwise
  bne @copy
  cpy bladeCount
  bcs @done
@copy:
  lda bladeSprites,y
  sta $0700,x
  lda #0
  sta bladeSprites,y
  inx
  iny
  bne @byte
@done:                      ; A is 0 here
  sta bladeCount
  stx $F4
  ldy $F4
  rts
farBladeSort:
  lda #$FB                  ; bank 3
  jsr $C04E
  jsr bladeSort
  jmp $E936                 ; back to Strider's bank ($F2 is 5 here)
.endif
.ifndef NO_LAZY
columnBytes:                  ; A = place in $0380-$03FF, $00/$01 = blocks of the screen
  tax
  and #$3F
  tay
@block:
  lda ($00),y
  sta $02
  ldy #0
  sty $08
  asl a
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
  ldy #4
  lda ($07),y
  sta $0380,x
  txa
  clc
  adc #8
  tax
  and #$3F
  tay
  cmp #8
  bcs @block
  rts
.endif
.ifndef NO_CACHE
lookNew3:
  sta tileShape,x
  jmp lookMap
.endif
  fill $DA47
  .include "stream.s"

.ifndef NO_CACHE
  .include "tilecache_a.s"
.else
; --- tile look-up: bank switches without the chain of jumps
  upto $DEC5
  jsr mapBank
  lda $F2
  cmp #2
  bne $DEE6
  lda $0208,x
  sta $09
  lda $0209,x
  sta $0A
  lda $020B,x
  sta $07
  lda $020C,x
  jmp $DF11
  fill $DEE6
.endif
