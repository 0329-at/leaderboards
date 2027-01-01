mod jobs

#target arm64
inst FMLA(vreg sum, vreg a, vreg b):(vreg d) -> {
    @assert(d.id == sum.id, 'the sum stays where it is')
    return 0x4e60cc00 | (b.id << 16) | (a.id << 5) | d.id
}

#target arm64
inst FADDP(vreg a):(freg64 d) -> { return 0x7e70d800 | (a.id << 5) | d.id }

macro step(reg sum, reg a, reg b, imm at) -> quote {
    f64x2 x = VLD [$a + $at]
    f64x2 y = VLD [$b + $at]
    $sum = FMLA $sum, x, y
}

// The sum of all a[i] * b[i], eight at once.
asm dot(ptr<f64> a, ptr<f64> b, i64 count):f64 {
    f64x2 s0 = 0
    f64x2 s1 = 0
    f64x2 s2 = 0
    f64x2 s3 = 0
loop:
    @step(s0, a, b, 0)
    @step(s1, a, b, 16)
    @step(s2, a, b, 32)
    @step(s3, a, b, 48)
    a = ADD a, 64
    b = ADD b, 64
    count = SUB count, 8
    BGT count, 0, loop
    s0 = VADD s0, s1
    s2 = VADD s2, s3
    s0 = VADD s0, s2
    f64 sum = FADDP s0
    RET sum
}

fn cell(num x):f64 { return ((x >> 8) % 1000) as f64 }

fn matrix(num dice, num n, num _):num {
    // The second one is turned, so that both are read row by row. Rows have zeros behind them, up to a number that eight divides.
    num row = (n + 7) / 8 * 8
    var a = room<f64>(0.0, n * row)
    var turned = room<f64>(0.0, n * row)
    for i in 0..n {
        for j in 0..n {
            dice = roll(dice)
            a[i * row + j] = cell(dice)
        }
    }
    for i in 0..n {
        for j in 0..n {
            dice = roll(dice)
            turned[j * row + i] = cell(dice)
        }
    }
    num total = 0
    for i in 0..n {
        for j in 0..n { total = fold(total, dot(&a[i * row], &turned[j * row], row as int) as num) }
    }
    return total
}
