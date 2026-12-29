; Helpers in unused space of the fixed bank (all zero in the original, no references)
  upto $E6CA
triTest:                    ; carry set, A = 0: a triangle jump may start
  lda aBuffer
  beq triNo
  lda lowRoof
  ora noJump538
  bne triNo
  lda jumpTimer
  beq :+
  lda wallMemory            ; during a jump the wall must have been touched
  beq triNo
: lda lastJumpDir
  eor facing
  and #3
  beq triNo                 ; same way as the last jump, as in the original
  jmp wallBehind
triNo:
  clc
  rts
.ifndef NO_CACHE
  .include "tilecache_b1.s"
.endif
  fill $E700

  upto $E7EA
physicsTimers:
  ldx aBuffer
  beq :+
  dex
: lda keysNew
  bpl :+
  ldx #A_BUFFER
: stx aBuffer
  ldx wallMemory
  beq :+
  dec wallMemory
: rts
jumpAsked:                  ; Z clear: start a jump
  lda locked4D9
  bne @no
  lda keysNew
  bmi @yes
  lda climbing              ; letting go of a wall or ceiling needs a fresh press
  bne @no
  lda aBuffer
@yes:
  rts
@no:
  lda #0
  rts
useJump:
  lda #0
  sta aBuffer
  sta wallMemory
  jmp jumpRow
