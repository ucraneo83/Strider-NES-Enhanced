; Strider (NES) Enhanced: whole-ROM build. Everything not written here is copied from the
; player's own original ROM at build time; no original data is stored in this repository.
.setcpu "6502"
.feature org_per_seg

.include "ram.inc"
.ifdef PLUS
  .include "arrowdata.inc"
  .include "unpack1.s"
.endif
.ifdef NO_MENU                ; the blade hook is in the space the menu changes free
  .ifndef NO_BLADE
    NO_BLADE = 1
  .endif
.endif
.ifdef NO_SCROLL              ; the new row builder is written for the new scrolling
  .ifndef NO_ROWS
    NO_ROWS = 1
  .endif
.endif
.ifdef NO_SCROLL              ; its hooks at the map changes are in the space the scrolling frees
  .ifndef NO_CACHE
    NO_CACHE = 1
  .endif
.endif
.ifdef NO_COMBAT              ; the tile memory uses space the combat changes free
  .ifndef NO_CACHE
    NO_CACHE = 1
  .endif
.endif
.ifdef NO_PHYSICS             ; the scroll fix has a part among the physics files
  .ifndef NO_ROWS
    NO_ROWS = 1
  .endif
  .ifndef NO_SCROLL
    NO_SCROLL = 1
  .endif
  .ifndef NO_SPRITEFIX
    NO_SPRITEFIX = 1
  .endif
  .ifndef NO_BLADE
    NO_BLADE = 1
  .endif
  .ifndef NO_CACHE
    NO_CACHE = 1
  .endif
.endif
.ifdef NO_ROWS                ; the preparation of the sprite grid is among the rows
  .ifndef NO_GRID
    NO_GRID = 1
  .endif
  .ifndef NO_LAZY
    NO_LAZY = 1
  .endif
  .ifndef NO_CANCEL
    NO_CANCEL = 1
  .endif
.endif
.if .defined(NO_ROWS) .or .defined(NO_CACHE) .or .defined(NO_GRID) .or .defined(NO_LAZY)   ; uses space all over the fixed bank
  .ifndef NO_SHOWN
    NO_SHOWN = 1
  .endif
.endif

; BANK n        start 16 KB bank n (bank 15 is fixed at $C000, the others run at $8000)
; upto addr     copy the original bytes up to addr. An overrun of the space makes this fail.
.macro BANK n
  .segment .sprintf("BANK%02d", n)
  curbank .set n
  .if n = 15
    curbase .set $C000
  .else
    curbase .set $8000
  .endif
  .org curbase
.endmacro
.macro upto addr
  .if (addr) < *
    .error .sprintf("patch runs %d bytes past $%04x", * - (addr), addr)
  .elseif (addr) > *
    .incbin "rom/strider.nes", $10 + curbank * $4000 + * - curbase, (addr) - *
  .endif
.endmacro
.macro fill addr            ; pad a replaced area with NOPs up to addr
  .if (addr) < *
    .error .sprintf("patch runs %d bytes past $%04x", * - (addr), addr)
  .elseif (addr) > *
    .res (addr) - *, $EA
  .endif
.endmacro

.segment "HEADER"
.ifdef PLUS                  ; the same board with 8 KB of battery memory (NES 2.0)
  .incbin "rom/strider.nes", 0, 6
  .byte $12
  .incbin "rom/strider.nes", 7, 3
  .byte $70
  .incbin "rom/strider.nes", 11, 5
.else                        ; ... or of ordinary memory: the spare sprite list
  .incbin "rom/strider.nes", 0, 10
  .byte $07
  .incbin "rom/strider.nes", 11, 5
.endif
BANK 0
  .include "sound0.s"
  upto $C000
BANK 1
.ifndef NO_PHYSICS
  .include "physics1.s"
.endif
  .include "speed.s"
.ifndef NO_PHYSICS
  .include "physics2.s"
.endif
  .include "menu.s"
  upto $C000
BANK 2
.ifdef PLUS
  .include "save2.s"
.endif
  upto $C000
BANK 3
.ifdef PLUS                  ; packed directions of the arrow
  upto $A25B
arrowPack4:
  ARROW_PACK4
  .assert * <= $A300, error, "into a tile of the game"
.endif
  .include "blade3.s"
  upto $C000
BANK 4
  upto $C000
BANK 5
.ifdef PLUS
  .include "save5.s"
.else
  upto $A530
  .include "title5.s"
.endif
  upto $C000
BANK 6
  upto $C000
BANK 7
.ifdef PLUS                  ; title: the menu moves up one row, the four lines of small print down one
  upto $8763
  .word $226B
  upto $8770
  .word $22AB
  upto $8780
  .word $232A
  upto $878F
  .word $2347
  upto $87A4
  .word $236A
  upto $87B2
  .word $2385
.endif
  upto $C000
BANK 8
.ifdef PLUS                  ; packed directions of the arrow
  upto $8D50
arrowPack3:
  ARROW_PACK3
  .assert * <= $8E90, error, "into a tile of the game"
.endif
  upto $C000
BANK 9
.ifdef PLUS
  .include "save9.s"
.endif
  upto $C000
BANK 10
  upto $C000
BANK 11
  upto $C000
BANK 12
.ifdef PLUS                  ; packed directions of the arrow
  upto $B640
arrowPack2:
  ARROW_PACK2
  .assert * <= $B800, error, "into a tile of the game"
.endif
  upto $C000
BANK 13
.ifdef PLUS
  .include "arrow13.s"
.else
  .include "spare13.s"
.endif
  upto $C000
BANK 14
  upto $C000
BANK 15
  .include "speed_low.s"
.ifndef NO_PHYSICS
  .include "physics_fixed.s"
.endif
  .include "speed_mid.s"
  .include "tilecache_b.s"
  .include "speed_high1.s"
  .include "combat_fixed.s"
  .include "speed_high.s"
  .include "onehit.s"
.ifndef NO_PHYSICS
  .include "physics_last.s"
.endif
  upto $10000
