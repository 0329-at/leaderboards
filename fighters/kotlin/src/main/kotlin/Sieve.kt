fun sieve(seed: UInt, n: Int): UInt {
    val top = n + (seed % 1000u).toInt()
    val crossed = BooleanArray(top + 1)
    var total = 0u
    for (i in 2..top) {
        if (crossed[i]) continue
        total = total * 31u + i.toUInt()
        for (k in i.toLong() * i..top step i.toLong()) crossed[k.toInt()] = true
    }
    return total
}
