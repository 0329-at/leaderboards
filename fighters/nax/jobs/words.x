mod jobs

type entry_t = struct {
    u64 word
    num count
}

fn words(num dice, num n, num _):num {
    num size = 1
    for size <= n { size *= 2 }
    var table = room<entry_t>(entry_t{}, size)
    num different = 0
    for i in 0..n {
        u64 word = dice.word()
        num at = (word * 0x9e3779b97f4a7c15 >> 32) as num & size - 1
        for table[at].word != word && table[at].count > 0 { at = at + 1 & size - 1 }
        if table[at].count == 0 { different += 1 }
        table[at].word = word
        table[at].count += 1
    }
    num total = 0
    for entry in table {
        if entry.count > 0 {
            num h = FNV
            for i in 0..(entry.word >> 56) { h = fnv(h, (entry.word >> i * 8) as u8) }
            total += h * entry.count * entry.count
        }
    }
    return total ^ different
}
