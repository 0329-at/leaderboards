use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, size: i64, rounds: i64) -> i64 {
    var dice = Dice.new(seed)
    let cells = size * size
    var grid = Bytes.zeroed(cells)
    var next = Bytes.zeroed(cells)
    for i in 0..cells {
        if (dice.roll() >> 30) == 0 { grid[i] = 1 }
    }
    for _ in 0..rounds {
        for y in 0..size {
            let ay = (if y == 0 { size - 1 } else { y - 1 }) * size
            let cy = y * size
            let by = (if y + 1 == size { 0 } else { y + 1 }) * size
            for x in 0..size {
                let lx = if x == 0 { size - 1 } else { x - 1 }
                let rx = if x + 1 == size { 0 } else { x + 1 }
                let near = grid[ay + lx] + grid[ay + x] + grid[ay + rx] +
                    grid[cy + lx] + grid[cy + rx] +
                    grid[by + lx] + grid[by + x] + grid[by + rx]
                next[cy + x] = if near == 3 || (near == 2 && grid[cy + x] != 0) { 1 } else { 0 }
            }
        }
        let tmp = grid
        grid = next
        next = tmp
    }
    var total: i64 = 0
    for i in 0..cells {
        total = (total * 31 + grid[i]) & MASK
    }
    total
}
