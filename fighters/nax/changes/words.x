mod jobs

type entry_t = struct {
    u64 word
    num count
}

// The larger, the more common, and among equals the earlier in the alphabet.
fn entry_t.rank(*self):u64 {
    return (self.count as u64 << 48) - (turned(self.word as num) as u64 << 16) - (turned((self.word >> 32) as num) >> 16) as u64
}

fn words(num dice, num n, num _):num {
    num size = 1
    for size <= n { size *= 2 }
    var table = room<entry_t>(entry_t{}, size)
    for i in 0..n {
        u64 word = dice.word()
        num at = (word * 0x9e3779b97f4a7c15 >> 32) as num & size - 1
        for table[at].word != word && table[at].count > 0 { at = at + 1 & size - 1 }
        table[at].word = word
        table[at].count += 1
    }
    num total = 0
    for i in 0..10 {
        for k in i..table.len() {
            if table[k].rank() > table[i].rank() {
                var other = table[i]
                table[i] = table[k]
                table[k] = other
            }
        }
        var entry = table[i]
        if entry.count > 0 {
            num h = FNV
            for i in 0..(entry.word >> 56) { h = fnv(h, (entry.word >> i * 8) as u8) }
            total = fold(total, h + entry.count)
        }
    }
    return total
}
