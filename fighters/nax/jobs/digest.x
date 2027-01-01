mod jobs

import arch.arm64
import arch.simd
import libc

// Four rounds, with four words of the block and a constant for each.
macro four(reg abcd, reg efgh, reg words, reg k, imm at) -> quote {
    u32x4 sum = VLD [$k + $at]
    sum = VADD sum, $words
    u32x4 old = $abcd
    $abcd = arm64.SHA256H $abcd, $efgh, sum
    $efgh = arm64.SHA256H2 $efgh, old, sum
}

// The 64 rounds over the block in w. All but the last 16 turn the words they used into the ones that come sixteen later.
macro rounds(reg abcd, reg efgh, reg k, ...[ident] w) -> {
    [syntax_t] lines = []
    for i in 0..16 {
        var now = w[i % 4]
        lines.push(quote { @four($abcd, $efgh, $now, $k, $(i * 16)) })
        if i < 12 {
            lines.push(quote {
                $now = arm64.SHA256SU0 $now, $(w[(i + 1) % 4])
                $now = arm64.SHA256SU1 $now, $(w[(i + 2) % 4]), $(w[(i + 3) % 4])
            })
        }
    }
    return lines
}

macro words(reg to, reg data, imm at) -> quote {
    u32x4 $to = VLD [$data + $at]
    $to = simd.BSWAP32 $to
}

// Blocks of 64 bytes at data go into the state at h. k is where the 64 constants are.
asm hash(anyptr h, anyptr data, i64 count, anyptr k) {
    u32x4 abcd = VLD [h]
    u32x4 efgh = VLD [h + 16]
loop:
    u32x4 abcd_before = abcd
    u32x4 efgh_before = efgh
    @words(a, data, 0)
    @words(b, data, 16)
    @words(c, data, 32)
    @words(d, data, 48)
    @rounds(abcd, efgh, k, a, b, c, d)
    abcd = VADD abcd, abcd_before
    efgh = VADD efgh, efgh_before
    data = ADD data, 64
    count = SUB count, 1
    BGT count, 0, loop
    [h] = VST abcd
    [h + 16] = VST efgh
    RET
}

type sha256_t = struct {
    [num;8] start
    [num;64] k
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

// Puts the hash of the n bytes at data into their place and gives its first number. There is room for 72 more behind them:
// a 1 bit, zeros up to the end of a block and the length in bits.
fn sha256_t.sum(*self, anyptr data, num n):num {
    var h = self.start
    num end = (n + 72) / 64 * 64
    libc.memset(data + n as anyptr, 0, (end - n) as u64)
    store<u8>(data, n, 128)
    store<num>(data, end - 4, big_endian(n * 8))
    hash(&h as anyptr, data, (end / 64) as int, &self.k as anyptr)
    for i in 0..8 { store<num>(data, i as num * 4, big_endian(h[i])) }
    return h[0]
}

fn digest(num dice, num n, num rounds):num {
    var data = pool.alloc(n as int + 72)
    for num i = 0; i < n; i += 8 {
        store<u64>(data, i, tops(dice, &leaps[0]))
        dice = leap(dice, 8)
    }
    var sha = sha256()
    num first = sha.sum(data, n)
    for round in 0..rounds { first = sha.sum(data, 32) }
    return first
}
