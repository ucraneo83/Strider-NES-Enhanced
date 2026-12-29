; part of the tile look-up, see tilecache_a.s
lookHit:                    ; remembered. Leaves what the original leaves behind: X = object, Y = its bank
  ldx $F1                   ; what the original leaves behind: X = object, Y = its bank
  lda #$F9
  ldy $F2
  cpy #2
  bne :+
  lda $020D,x
: tay
  cmp $5E                   ; $5E is right whenever object code runs (docs/MEMORY.md)
  beq :+
  jsr $C18A
:
  lda $02
  jmp $E032
