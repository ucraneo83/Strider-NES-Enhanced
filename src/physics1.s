; Jump, triangle jump and wall collision (bank 1)

; --- (see actions below) attack and jump while movement is skipped
  upto $83BD
  jsr actions

.ifndef NO_BLADE
  upto $83D5
  jsr playerSprites
.endif
; --- A wall in front is not a reason to push the player back 4 px, unless he is inside it
  upto $884B
  jsr ejectIfInside
  upto $88AE
  jsr ejectIfInside

; --- button memory: the routine for attack and jump is called from two places, the second one while the
; screen update is still busy and movement is skipped. Both must see every press
  upto $8B00
  jsr actions

  .include "scroll1.s"
; --- stepping down onto a slope: the original looked up its direction in the (empty) tile at the feet
  upto $8E1B
  jsr stepDown
  jmp $902A
  fill $8E27

; --- jumping with something solid in front of the head
  upto $8F1D
  jsr headInside
  bne $8F6F                 ; a ceiling: ceilingHit has dealt with it, keep moving
  beq $8F7D                 ; only a wall: stop sideways, keep the jump
headInside:                 ; tile at head height within the body; Z = free
  lda playerY
  pha
  sec
  sbc headHeight
  sta playerY
  jsr tileAtSide
  tay
  pla
  sta playerY
  tya
  and #3
  rts
ejectIfInside:
  jsr headInside
  beq :+
  jmp $A1ED
: rts
; Standing or walking: the height on a slope is worked out from the middle of the player, so the tile must
; come from there too. The original took it 8 px behind or 6 px ahead, and hopped at both ends of a slope.
groundTile:                 ; A = the tile at the side; returns the one to stand on
  ldy jumpTimer
  bne @side
  pha
  jsr tileAt
  tay
  jsr isSlope
  bcc @middle
  pla
  jsr isSlope
  bcs @side
  pha
@middle:
  pla
  tya
@side:
  rts
isSlope:                    ; carry clear: A is a slope. Keeps A and Y
  pha
  and #3
  tax
  dex
  cpx #2
  pla
  rts
actions:
.ifndef NO_COMBAT
  jsr attackBuffer1
.else
  jsr physicsTimers
.endif
  jmp $96FD
  fill $8F6F

; --- side of the body against a wall during a jump: the original ended the jump here
  upto $93A2
  lda #WALL_MEMORY
  sta wallMemory
  bne $93CB
ceilingHit:                 ; head in a ceiling while rising: glide along it. The arc keeps its length,
  lda velY                  ; so every jump under a low ceiling reaches as far as in the original
  bpl :+
  lda #<-$180               ; the rising half gets +1.5 later ($8FF4), which makes 0
  sta velYlo
  lda #>-$180
  sta velY
: rts
stepDown:                   ; A = the slope below the feet (1 or 2)
  sta tileFeet
  lda playerY
  clc
  adc #8
  sta playerY
  rts
  fill $93CB
  upto $940C
  jsr ceilingHit
  jmp $9414
  fill $9414

  upto $95BE                ; 16 bytes nothing refers to
  .include "combat.s"
  fill $95CE

.ifndef NO_COMBAT
  upto $97CD
  jsr swingStart            ; (the original: only the sound, $C037)
.endif
; --- the triangle jump is also possible while the jump is still running
  upto $97E6
  jmp triInJump
  upto $97FC
  jsr triTest
  bcs doTri
  lda tileFeet              ; as the original at $9839
  and #3
  bne $9865
  rts
triInJump:
  jsr triTest
  bcs doTri
  jmp $98E9
doTri:
  sta aBuffer               ; triTest returns A = 0
  sta wallMemory
  lda facing
  sta lastJumpDir
  lda #1
  ora flags561
  sta flags561
  ldy #3
  sty jumpKind
  jmp $98E3
.ifndef NO_COMBAT
attackBuffer2:              ; Z set: no B press lately
  beq :+
  lda swing
  bne :+
  lda keysNew
  ora #$40
  sta keysNew
: jmp physicsTimers
.endif
  fill $9840
  rts                       ; the code after $9865 leaves through this one
; The extra look-up costs 600 cycles, so it is skipped on flat ground, where nothing can change:
feetTile:                   ; free both ahead (looked up earlier this frame) and at the side
  jsr tileAtSide
  tay
  ora tileSide
  and #3
  beq :+
  tya
  jmp groundTile
: rts
belowTile:                  ; solid both ahead (last frame) and at the side
  jsr tileAtSide
  tay
  and tileAhead
  and #3
  cmp #3
  tya
  bcs :-
  jmp groundTile
  fill $9865
  upto $9870
  jsr jumpAsked             ; also checks $04D9
  beq $9840
  fill $9879
  upto $98E0
  jsr useJump

