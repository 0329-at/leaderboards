mod jobs

const LETTERS = 0xffffffffffff

// FNV-1a again, for six letters in one number. A 0 is no letter. How many there are can't be foreseen, so there is no
// jump for it.
fn spell(u64 word):num {
    num hash = 2166136261
    for i in 0..6 {
        num letter = (word >> 40) as num & 255
        num next = (hash ^ letter) * 16777619
        hash = letter > 0 ? next : hash
        word <<= 8
    }
    return hash
}

fn words(num dice, num n, num _):num {
    // A hash table that always has free places. Which one a word gets is up to the top half of the product. An entry is
    // how often the word came, and behind it in 48 bits its letters, the first one on top.
    int size = 1
    for size <= n as int { size *= 2 }
    var table = list<u64>(0, size as num)
    for i in 0..n {
        u64 word = flip(dice.word()) >> 16
        int at = (word * 0x9e3779b97f4a7c15 >> 32) as int & size - 1
        for table[at] > 0 && table[at] << 16 != word << 16 { at = at + 1 & size - 1 }
        table[at] = (table[at] | word) + (1 << 48)
    }
    num total = 0
    // The letters are turned around, so that of words as common as each other the first one in the alphabet is the largest.
    u64 last = 0 - 1
    for i in 0..10 {
        u64 best = LETTERS
        for entry in table {
            u64 key = entry ^ LETTERS
            best = key > best && key < last ? key : best
        }
        num count = (best >> 48) as num
        if count > 0 { total = fold(total, spell(best ^ LETTERS) + count) }
        last = best
    }
    return total
}
