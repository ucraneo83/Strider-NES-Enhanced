; Pause menu (bank 1)
.ifndef NO_MENU
  upto $A6E0
  jsr drawFrame
  ldx #>$B5D3               ; the original's texts
  ldy #<$B5D3
  jsr $B714
  jsr drawStats
  jsr drawGoal
  jmp $A704
.ifndef NO_BLADE
playerSprites:              ; (space left over here) Strider, then the blade put in its place
  lda $F4
  pha
  jsr $8A0C
  pla
  tax
  lda swing
  beq :+
  jmp farBladeSort
: rts
.endif
  fill $A704
; --- the cursor starts on the trick used last
  upto $A761
  jsr lastTrickCursor
; --- the menu does not wait half a second any more before it appears
  upto $A793
  lda #4
  upto $A7B4
  jsr keepTrick
; --- B closes the menu too, not only Select
  upto $A889
  and #$60

.ifdef PLUS
  upto $A88E
  .word menuKey
.endif

; --- level, health, energy, sword level. The original kept these as finished texts for all ten levels
  upto $A9E2
statHigh: .byte $20, $20, $20, $21
statLow:  .byte $6A, $AA, $EA, $2A
statFrom: .byte 0, 0, 2, 1            ; place in the level table $9982: health, sword, energy
drawStats:
  ldx #3
@stat:
  stx $0B
  lda $2002
  lda statHigh,x
  sta $2006
  lda statLow,x
  sta $2006
  lda level
  sec
  adc #0                    ; the level itself, counted from 1
  cpx #0
  beq @number
  lda level
  asl a
  adc level
  adc statFrom,x
  tay
  lda $9982,y
@number:
  jsr $A467                 ; A, X, Y = hundreds, tens, ones
  sty $0C
  stx $0D
  tay
  lda level
  cmp #8                    ; three digits from level 9 on
  bcc @tens
  tya
  jsr digit
@tens:
  tya
  ora $0D                   ; no leading zero
  beq :+
  lda $0D
  ora #$80
  bne @put
: lda #$A0
@put:
  sta $2007
  lda $0C
  ora #$80
  sta $2007
  ldx $0B
  dex
  bpl @stat
  rts
digit:                      ; blank for 0
  beq :+
  ora #$80
  bne @put
: lda #$A0
@put:
  sta $2007
  rts
lastTrickCursor:
  lda lastTrick
  ldx level
  cmp $B149,x               ; tricks known at this level
  bcc :+
  lda #0
: sta $04B7
  ldx #0
  rts
keepTrick:
  ldy $04B7
  sty lastTrick
  rts
frameRows:                  ; which row, how often
  .byte tTop-texts, 1, rFull-texts, 2, rUpper-texts, 9, rLine-texts, 1, rLower-texts, 5
  .byte rLine-texts, 1, rLower-texts, 5, rKeys-texts, 1, rLower-texts, 5, rFull-texts, 3
frameEnd:
drawFrame:
  ldx #0
@next:
  txa
  pha
  lda frameRows+1,x
  sta $09
@repeat:
  pla
  pha
  tax
  ldy frameRows,x
  jsr drawText
  dec $09
  bne @repeat
  pla
  tax
  inx
  inx
  cpx #frameEnd-frameRows
  bne @next
  rts
.ifndef NO_COMBAT
swingStart:                 ; every swing has a number, so that it hits an enemy only once (combat_fixed.s)
  inc swingNo
  bne :+
  inc swingNo
: jmp $C037
.endif
  fill $AAB2

; --- the two skills the game writes into the same box move down to its last two rows
.ifdef PLUS
  upto $B326
  jsr passAccepted
.endif
  upto $B3AA
  .byte $E3, $21            ; SLIDE IN, row 15 (was 13)
  upto $B3AF
  .byte $03, $22            ; PLASMA ARROW, row 16 (was 15)

; --- texts of the frame and the goal. The original stored the frame row by row; now each kind of row is
; described once and repeated
  upto $B4A2
texts:                      ; tile codes as in the original texts: FE n t = n times t, FD h l = place, FF = end
tTop:   .byte $FD, $20, $00, $FF
rFull:  .byte $FE, 32, $7F, $FF
rUpper: .byte $FE, 2, $7F, $FE, 11, $20, $7F, $20, $20, $20, $7F, $FE, 12, $20, $FE, 2, $7F, $FF
rLine:  .byte $FE, 18, $7F, $FE, 12, $20, $FE, 2, $7F, $FF
rLower: .byte $FE, 2, $7F, $FE, 15, $20, $7F, $FE, 12, $20, $FE, 2, $7F, $FF
rKeys:  .byte $FE, 2, $7F, $FE, 15, $20, $FE, 15, $7F, $FF
drawGoal:                   ; goal5.s in bank 5
.ifdef PLUS
  ldx #<(goalEntry-1)
  jmp callSave
.else
  jmp callGoal
.endif
drawText:                   ; Y = text, from `texts`
  tya
  clc
  adc #<texts
  tay
  lda #0
  adc #>texts
  tax
  jmp $B714
.ifdef PLUS                  ; the rest of the stored screens' room: the unpacker of the arrow's directions
  UNPACK_1
  UNPACK_2
.endif
  fill $B5D3
.endif
