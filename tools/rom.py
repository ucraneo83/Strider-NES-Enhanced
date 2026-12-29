"""ROM check and BPS patches for Strider (NES) Enhanced. Python 3, no other packages.

  rom.py check  <your rom.nes>                      is this the right original?
  rom.py apply  <your rom.nes> <patch.bps> <out.nes>
  rom.py make   <original.nes> <new.nes> <out.bps>  (developers; the patch is applied back and compared)

Only the 256 KB of game data matter for `check`: the 16-byte iNES header exists in several styles.
`apply` puts the standard header on first, so any correct dump works.
"""
import hashlib, sys, zlib

HEADER = bytes.fromhex("4e45531a100010080000000700000001")     # NES 2.0, MMC1, 256 KB PRG, 8 KB CHR-RAM
GAME_SHA1 = "1df12a7b72f3d2a0c506216acf8acc0a81b923f7"         # the 256 KB without a header


def normal(data):
    """the original with the standard header, or an explanation of what is wrong"""
    body = data[16:] if data[:4] == b"NES\x1a" else data
    if len(body) != 0x40000:
        raise SystemExit(f"Not Strider (USA) for NES: {len(body)} bytes of game data, expected 262144.")
    if hashlib.sha1(body).hexdigest() != GAME_SHA1:
        raise SystemExit("The size fits, but this is not an unmodified Strider (USA) for NES.")
    return HEADER + body


def number(n):
    out = bytearray()
    while True:
        x = n & 127
        n >>= 7
        if not n:
            return bytes(out) + bytes([x | 128])
        out.append(x)
        n -= 1


def make(src, dst):
    out = bytearray(b"BPS1" + number(len(src)) + number(len(dst)) + number(0))
    i = 0
    while i < len(dst):
        same = i < len(src) and src[i] == dst[i]
        j = i
        while j < len(dst) and (j < len(src) and src[j] == dst[j]) == same:
            j += 1
        out += number((j - i - 1) << 2 | (0 if same else 1))    # SourceRead / TargetRead
        if not same:
            out += dst[i:j]
        i = j
    out += zlib.crc32(src).to_bytes(4, "little") + zlib.crc32(dst).to_bytes(4, "little")
    return bytes(out + zlib.crc32(out).to_bytes(4, "little"))


def apply(src, patch):
    if patch[:4] != b"BPS1" or zlib.crc32(patch[:-4]) != int.from_bytes(patch[-4:], "little"):
        raise SystemExit("The patch file is damaged.")
    pos = 4

    def num():
        nonlocal pos
        n, shift = 0, 1
        while True:
            x = patch[pos]; pos += 1
            n += (x & 127) * shift
            if x & 128:
                return n
            shift <<= 7
            n += shift
    size, target, meta = num(), num(), num()
    pos += meta
    if size != len(src) or zlib.crc32(src) != int.from_bytes(patch[-12:-8], "little"):
        raise SystemExit("This patch is for a different ROM.")
    out, s, t = bytearray(), 0, 0
    while pos < len(patch) - 12:
        x = num(); kind, n = x & 3, (x >> 2) + 1
        if kind == 0:
            out += src[len(out):len(out) + n]
        elif kind == 1:
            out += patch[pos:pos + n]; pos += n
        else:
            d = num(); d = -(d >> 1) if d & 1 else d >> 1
            if kind == 2:
                s += d; out += src[s:s + n]; s += n
            else:
                t += d
                for _ in range(n):
                    out.append(out[t]); t += 1
    if len(out) != target or zlib.crc32(out) != int.from_bytes(patch[-8:-4], "little"):
        raise SystemExit("The result is wrong; nothing was written.")
    return bytes(out)


def read(p):
    with open(p, "rb") as f:
        return f.read()


def main(a):
    if len(a) == 2 and a[0] == "check":
        d = normal(read(a[1]))
        print("OK: Strider (USA) for NES." + ("" if d == read(a[1]) else " The header is an older style; that is fine."))
    elif len(a) == 4 and a[0] == "apply":
        d = apply(normal(read(a[1])), read(a[2]))
        with open(a[3], "wb") as f:
            f.write(d)
        print(f"Written: {a[3]}  CRC32 {zlib.crc32(d):08X}")
    elif len(a) == 4 and a[0] == "make":
        s, d = normal(read(a[1])), read(a[2]); p = make(s, d)
        assert apply(s, p) == d
        with open(a[3], "wb") as f:
            f.write(p)
        print(f"{a[3]}: {len(p)} bytes, gives CRC32 {zlib.crc32(d):08X}")
    else:
        raise SystemExit(__doc__)


if __name__ == "__main__":
    main(sys.argv[1:])
