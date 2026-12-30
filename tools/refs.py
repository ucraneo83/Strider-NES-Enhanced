"""refs.py <original.nes> <new.nes>: does original code that is still there jump into a changed area?
Reports each branch/jump target inside a changed area unless it is listed as KNOWN (an entry that was kept
on purpose, or bytes that only look like a jump)."""
import sys
KNOWN = {(1, 0x9840): "RTS kept there", (1, 0x97E6): "start of the replaced JMP",
         # starts of replaced routines
         (1, 0x9870): "", (1, 0x9D6A): "", (1, 0x9EDF): "", (15, 0xC10F): "", (15, 0xC81A): "", (15, 0xC66A): "title cursor, entry kept (Plus)", (15, 0xD6A6): "", (15, 0xD747): "RTS kept", (15, 0xE943): "",
         (15, 0xDEC5): "tile look-up, entry kept", (15, 0xDFB8): "tile look-up, entry kept", (15, 0xD3A7): "entry kept",
         (15, 0xEA24): "sword test, entry kept",
         # entries of the row and column builder (rows.s)
         (15, 0xDAFD): "start of the replaced loop", (15, 0xD7B2): "", (15, 0xD0AF): "", (15, 0xD217): "", (15, 0xD5C7): "", (15, 0xD5C9): "", (15, 0xD5B2): "", (15, 0xD5B4): "", (15, 0xD4CE): "", (15, 0xD4D0): "", (15, 0xD58E): "", (15, 0xD590): ""}
NOT_CODE = {(1, 0x8FBD), (1, 0x986F), (1, 0x987D), (1, 0xAD41), (15, 0xD1A3), (15, 0xD905), (15, 0xE831), (15, 0xFF9A),
            (15, 0xC8A3), (15, 0xDA51), (15, 0xEF74), (15, 0xEFBB), (15, 0xEFC0), (15, 0xEFC5), (15, 0xEFCC),
            (15, 0xC895), (15, 0xE9FA), (15, 0xE9C3), (15, 0xECA1),
            (1, 0xAADC), (1, 0xB48C), (1, 0xB48D), (1, 0xB48E), (1, 0xB48F), (1, 0xB490), (1, 0xB491),
            (1, 0x9EA6), (1, 0xB73C), (1, 0xB789), (1, 0xB7AE), (15, 0xC279), (15, 0xC28F), (15, 0xC2D6),   # sta $2007 / dex / bne
            (15, 0xEFD2), (15, 0xCDA5), (15, 0xCBB1), (15, 0xDEB0), (15, 0xE965), (15, 0xE972),      # operands and a table
            (15, 0xD862), (1, 0x8CD7), (1, 0x8D1B), (15, 0xD782), (15, 0xD786)}   # the last six: colours
REL = {0x90, 0xB0, 0xF0, 0x30, 0xD0, 0x10, 0x50, 0x70}
a, b = (open(p, "rb").read()[16:] for p in sys.argv[1:3])
bad = 0
for bk in (1, 15):
    base = 0xC000 if bk == 15 else 0x8000
    old, new = a[bk*0x4000:(bk+1)*0x4000], b[bk*0x4000:(bk+1)*0x4000]
    ch = {base + i for i in range(0x4000) if old[i] != new[i]}
    if bk == 1: b1 = ch
    for src in (1, 15) if bk == 15 else (1, 15):
        sb = 0xC000 if src == 15 else 0x8000
        o, n = a[src*0x4000:(src+1)*0x4000], b[src*0x4000:(src+1)*0x4000]
        for i in range(0x3FFE):
            op, pc = o[i], sb + i
            if op in REL and src == bk: t, l = pc + 2 + (o[i+1] ^ 128) - 128, 2
            elif op in (0x20, 0x4C): t, l = o[i+1] | o[i+2] << 8, 3
            else: continue
            if o[i:i+l] != n[i:i+l] or t not in ch or (src, pc) in NOT_CODE: continue
            if (bk, t) in KNOWN: continue
            print("bank %d $%04X jumps to $%04X, inside changed code" % (src, pc, t)); bad = 1
sys.exit(bad)
