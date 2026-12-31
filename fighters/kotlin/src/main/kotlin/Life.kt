fun step(grid: Array<ByteArray>): Array<ByteArray> {
    val size = grid.size
    return Array(size) { y ->
        val row = grid[y]
        val above = grid[(y + size - 1) % size]
        val below = grid[(y + 1) % size]
        ByteArray(size) { x ->
            val left = if (x > 0) x - 1 else size - 1
            val right = if (x + 1 < size) x + 1 else 0
            val near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
            if (near == 3 || near == 2 && row[x] > 0) 1 else 0
        }
    }
}

fun life(seed: UInt, size: Int, rounds: Int): UInt {
    val dice = Dice(seed)
    var grid = Array(size) { ByteArray(size) { if (dice.roll() shr 30 == 0u) 1 else 0 } }
    repeat(rounds) { grid = step(grid) }
    return grid.fold(0u) { total, row -> row.fold(total) { sum, cell -> sum * 31u + cell.toUInt() } }
}
