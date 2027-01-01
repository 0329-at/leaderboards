mod jobs

import arch.arm64
import arch.simd
import libc

// What SHA-256 starts with, and a number for each of its 64 rounds.
type sha256_t = struct {
    [num;8] start
    [num;64] k
}

macro words(reg to, reg data, imm at) -> quote {
    u32x4 $to = VLD [$data + $at]
    $to = simd.BSWAP32 $to
}

// The hash of blocks of 64 bytes at data goes to `to`.
asm hash(ptr<sha256_t> sha, anyptr data, i64 count, anyptr to) {
    u32x4 abcd = VLD [sha]
    u32x4 efgh = VLD [sha + 16]
block:
    u32x4 abcd_before = abcd
    u32x4 efgh_before = efgh
    @words(a, data, 0)
    @words(b, data, 16)
    @words(c, data, 32)
    @words(d, data, 48)
    i64 at = 32
rounds:
    // Four rounds with the words in a, which then become the ones that are needed sixteen rounds later.
    u32x4 sum = VLD [sha + at]
    sum = VADD sum, a
    u32x4 old = abcd
    abcd = arm64.SHA256H abcd, efgh, sum
    efgh = arm64.SHA256H2 efgh, old, sum
    a = arm64.SHA256SU0 a, b
    u32x4 later = arm64.SHA256SU1 a, c, d
    a = b
    b = c
    c = d
    d = later
    at = ADD at, 16
    BLT at, 288, rounds
    abcd = VADD abcd, abcd_before
    efgh = VADD efgh, efgh_before
    data = ADD data, 64
    count = SUB count, 1
    BGT count, 0, block
    abcd = simd.BSWAP32 abcd
    efgh = simd.BSWAP32 efgh
    [to] = VST abcd
    [to + 16] = VST efgh
    RET
}

// The first 32 bits behind the point.
fn fraction(f64 x):num { return (x * 4294967296.0) as i64 as num }

fn sha256():sha256_t {
    var sha = sha256_t{}
    int found = 0
    for int i = 2; found < 64; i += 1 {
        int divisor = 2
        for i % divisor != 0 { divisor += 1 }
        if divisor == i {
            sha.k[found] = fraction(libc.cbrt(i as f64))
            if found < 8 { sha.start[found] = fraction(libc.sqrt(i as f64)) }
            found += 1
        }
    }
    return sha
}

// What is hashed gets a 1 bit, zeros up to the end of a block and its length in bits. There is room for 72 more bytes.
fn text_t.pad(*self) {
    u64 size = self.len() as u64 * 8
    self.push(128)
    for self.len() % 64 != 56 { self.push(0) }
    self.eight(8, flip(size))
}

fn digest(num dice, num n, num rounds):num {
    var sha = sha256()
    var data = text(n + 72)
    for num i = 0; i < n; i += 8 {
        data.eight(8, tops(dice, &leaps[0]))
        dice = leap(dice, 8)
    }
    // Back to n bytes.
    data.more(n as int - data.len())
    data.pad()
    var last = text(64)
    last.more(32)
    last.pad()
    hash(&sha, &data[0] as anyptr, data.len() / 64, &last[0] as anyptr)
    for round in 0..rounds { hash(&sha, &last[0] as anyptr, 1, &last[0] as anyptr) }
    return (flip(*(&last[0] as anyptr as ptr<u64>)) >> 32) as num
}
