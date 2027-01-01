mod jobs

import libc

type entry_t = struct {
    u64 word
    num count
}

// More common than the other one, or as common and earlier in the alphabet.
fn entry_t.before(*self, ptr<entry_t> other):bool {
    if self.count != other.count { return self.count > other.count }
    return libc.strcmp(&self.word as libc.cstr, &other.word as libc.cstr) < 0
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
    num total = 0
    var name = text(8)
    for i in 0..10 {
        var entry = &table[0]
        for at in 1..size {
            if table[at].before(entry) { entry = &table[at] }
        }
        name.len = 0
        name.word(entry.word)
        total = fold(total, name.hash() + entry.count)
        // So that it is not found again.
        entry.count = 0
    }
    return total
}
