mod jobs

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
    // A hash table that always has free places. Which one a word gets is up to the top half of the product. A word is its
    // letters in 48 bits, the first one on top.
    int size = 1
    for size <= n as int { size *= 2 }
    var table = list<u64>(0, size as num)
    var counts = list<num>(0, size as num)
    for i in 0..n {
        u64 word = flip(dice.word()) >> 16
        int at = (word * 0x9e3779b97f4a7c15 >> 32) as int & size - 1
        for table[at] > 0 && table[at] != word { at = at + 1 & size - 1 }
        table[at] = word
        counts[at] += 1
    }
    num total = 0
    for i in 0..10 {
        // The most common word that is left, of equal ones the first in the alphabet.
        int best = 0
        for k, count in counts {
            if count > counts[best] || count == counts[best] && table[k] < table[best] { best = k }
        }
        if counts[best] > 0 { total = fold(total, spell(table[best]) + counts[best]) }
        counts[best] = 0
    }
    return total
}
