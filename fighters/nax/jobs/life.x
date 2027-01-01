mod jobs

#target arm64
inst EQ(vreg a, vreg b):(vreg d) -> { return 0x6e208c00 | (b.id << 16) | (a.id << 5) | d.id }              // cmeq d.16b, a, b

// The sum of three cells side by side, for sixteen places at once.
macro three(reg sum, reg at) -> quote {
    $sum = VLD [$at - 1]
    u8x16 more = VLD [$at]
    $sum = VADD $sum, more
    more = VLD [$at + 1]
    $sum = VADD $sum, more
}

// One row of the next round. A cell lives when it has three neighbours, or when it lives and has two.
asm grow(ptr<u8> grid, ptr<u8> next, i64 row, i64 left) {
    ptr<u8> above = SUB grid, row
    ptr<u8> below = ADD grid, row
    num ones = 0x01010101
    u8x16 one = SPLAT ones
    ones = 0x03030303
    u8x16 rule = SPLAT ones
loop:
    u8x16 near = 0
    u8x16 sum = 0
    @three(near, above)
    @three(sum, below)
    near = VADD near, sum
    sum = VLD [grid - 1]
    near = VADD near, sum
    sum = VLD [grid + 1]
    near = VADD near, sum
    sum = VLD [grid]
    near = VOR near, sum
    near = EQ near, rule
    near = VAND near, one
    [next] = VST near
    above = ADD above, 16
    below = ADD below, 16
    grid = ADD grid, 16
    next = ADD next, 16
    left = SUB left, 16
    BGT left, 0, loop
    RET
}

fn life(num dice, num size, num rounds):num {
    // A frame of one cell around the square repeats the cells of the other side.
    num row = size + 2
    var grid = room<u8>(0, row * row + 16)
    var next = room<u8>(0, row * row + 16)
    for y in 1..(size + 1) {
        for x in 1..(size + 1) {
            dice = roll(dice)
            grid[y * row + x] = dice >> 30 == 0 ? 1 : 0
        }
    }
    for round in 0..rounds {
        for y in 1..(size + 1) {
            grid[y * row] = grid[y * row + size]
            grid[y * row + size + 1] = grid[y * row + 1]
        }
        for x in 0..row {
            grid[x] = grid[size * row + x]
            grid[(size + 1) * row + x] = grid[row + x]
        }
        for y in 1..(size + 1) { grow(&grid[y * row + 1], &next[y * row + 1], row as int, size as int) }
        var old = grid
        grid = next
        next = old
    }
    num total = 0
    for y in 1..(size + 1) {
        for x in 1..(size + 1) { total = fold(total, grid[y * row + x] as num) }
    }
    return total
}
