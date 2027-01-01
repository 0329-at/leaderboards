mod jobs

type entry_t = struct {
    u64 word
    num count
}

fn words(num dice, num n, num _):num {
    // A hash table that always has free places. Which one a word gets is up to the top half of the product.
    num size = 1
    for size <= n { size *= 2 }
    var table = list(entry_t{}, size)
    for i in 0..n {
        u64 word = dice.word()
        num at = (word * 0x9e3779b97f4a7c15 >> 32) as num & size - 1
        for table[at].word != word && table[at].count > 0 { at = at + 1 & size - 1 }
        table[at].word = word
        table[at].count += 1
    }
    num different = 0
    num total = 0
    var name = text(8)
    for entry in table {
        if entry.count == 0 { continue }
        different += 1
        name.len = 0
        name.word(entry.word)
        total += name.hash() * entry.count * entry.count
    }
    return total ^ different
}
