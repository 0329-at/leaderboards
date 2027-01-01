mod jobs

fn sieve(num seed, num n, num _):num {
    num top = n + seed % 1000
    num total = 2
    // One place for each odd number.
    var crossed = room<bool>(false, top / 2 + 1)
    for num i = 3; i <= top; i += 2 {
        if crossed[i / 2] { continue }
        total = fold(total, i as u64)
        for u64 k = i as u64 * i as u64 / 2; k <= (top / 2) as u64; k += i as u64 { crossed[k] = true }
    }
    return total
}
