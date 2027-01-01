mod jobs

import libc

// 64 bytes at data go into the state at h. k is where the 64 constants are.
#target arm64
inst SHA256(reg64 h, reg64 data, reg64 k):(arm64.V0 _, arm64.V1 _, arm64.V2 _, arm64.V3 _, arm64.V4 _, arm64.V5 _, arm64.V6 _, arm64.V7 _, arm64.V16 _, arm64.V17 _) -> {
    [u32] code = [
        0x4c40a800 | (h.id << 5),                       // ld1 {v0.4s-v1.4s}, [h]
        0x4c402804 | (data.id << 5),                    // ld1 {v4.4s-v7.4s}, [data]
        0x4ea01c02,                                     // mov v2, v0
        0x4ea11c23,                                     // mov v3, v1
    ]
    for u32 i = 4; i < 8; i += 1 { code.push(0x6e200800 | (i << 5) | i) }           // rev32 vi.16b
    for u32 i = 0; i < 16; i += 1 {
        u32 w = 4 + (i & 3)
        code.push(0x3dc00010 | (i << 10) | (k.id << 5))                             // ldr q16, [k, i * 16]
        code.push(0x4eb08410 | (w << 5) | (16 << 16))                               // add v16.4s, w, v16.4s
        code.push(0x4ea01c11)                                                       // mov v17, v0
        code.push(0x5e104020)                                                       // sha256h q0, q1, v16.4s
        code.push(0x5e105221)                                                       // sha256h2 q1, q17, v16.4s
        if i < 12 {
            code.push(0x5e282800 | ((4 + (i + 1 & 3)) << 5) | w)                                    // sha256su0 w, w1
            code.push(0x5e006000 | ((4 + (i + 3 & 3)) << 16) | ((4 + (i + 2 & 3)) << 5) | w)        // sha256su1 w, w2, w3
        }
    }
    code.push(0x4ea28400)                               // add v0.4s, v0.4s, v2.4s
    code.push(0x4ea38421)                               // add v1.4s, v1.4s, v3.4s
    code.push(0x4c00a800 | (h.id << 5))                 // st1 {v0.4s-v1.4s}, [h]
    return code
}

asm hash(anyptr h, anyptr data, i64 count, anyptr k) {
loop:
    SHA256 h, data, k
    data = ADD data, 64
    count = SUB count, 1
    BGT count, 0, loop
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

// The hash of the first n bytes. There is room for 72 more behind them: a 1 bit, zeros up to the end of a block and the length in bits.
fn sha256_t.sum(*self, anyptr data, num n):[num;8] {
    var h = self.start
    num end = (n + 72) / 64 * 64
    libc.memset(data + n as anyptr, 0, (end - n) as u64)
    store<u8>(data, n, 128)
    store<num>(data, end - 4, turned(n * 8))
    hash(&h as anyptr, data, (end / 64) as int, &self.k as anyptr)
    for i in 0..8 { h[i] = turned(h[i]) }
    return h
}

fn digest(num dice, num n, num rounds):num {
    var data = pool.alloc(n as int + 72)
    for num i = 0; i < n; i += 8 {
        store<u64>(data, i, tops(dice, &leaps[0]))
        dice = leap(dice, 8)
    }
    var sha = sha256()
    var h = sha.sum(data, n)
    for round in 0..rounds {
        store<[num;8]>(data, 0, h)
        h = sha.sum(data, 32)
    }
    return turned(h[0])
}
