; part of the tile look-up, see tilecache_a.s
lookCell2:
  lda $07
  and #8
  beq :+
  iny
: lda $09
  lsr a
  lsr a
  lsr a
  lsr a                     ; carry: right half
  jmp lookCell3
