mod jobs

// A byte, or two parts joined. Its code is the last `size` bits of `bits`.
type code_t = struct {
    u64 count
    u64 bits
    u64 size
    [num;2] parts
}

// Takes the rarest one out, of equal ones the first, and gives its place and count. One that is not there has the count 0,
// and 0 - 1 is more than any other.
fn rarest([code_t] tree):(num, u64) {
    num best = 0
    for i in 1..511 {
        if tree[i].count - 1 < tree[best].count - 1 { best = i as num }
    }
    u64 count = tree[best].count
    tree[best].count = 0
    return (best, count)
}

// A Huffman tree. The bytes come first and behind them what is joined, the whole tree last.
fn plant(string data):[code_t] {
    var tree = list<code_t>(code_t{}, 511)
    num top = 255
    for byte in data {
        if tree[byte].count == 0 { top += 1 }
        tree[byte].count += 1
    }
    for i in 256..top {
        var (left, count) = rarest(tree)
        var (right, more) = rarest(tree)
        tree[i] = code_t{count: count + more, parts: [left, right]}
    }
    for num i = top - 1; i > 255; i -= 1 {
        for side in 0..2 {
            var part = &tree[tree[i].parts[side]]
            part.bits = tree[i].bits * 2 + side as u64
            part.size = tree[i].size + 1
        }
    }
    return tree
}

// Writes the last 32 of these bits, the highest one first.
fn text_t.four(*self, u64 bits) {
    store<num>(&self.bytes[0] as anyptr, self.len, big_endian(bits as num))
    self.len += 4
}

// The codes of all bytes one after another, and how many bits they have.
fn pack(string data, [code_t] tree):(text_t, num) {
    var out = text(data.len() as num * 4)
    u64 hold = 0
    u64 held = 0
    for byte in data {
        var code = &tree[byte]
        hold = hold << code.size | code.bits
        held += code.size
        if held >= 32 {
            held -= 32
            out.four(hold >> held)
        }
    }
    num total = out.len * 8 + held as num
    out.four(hold << (32 - held))
    out.len = (total + 7) / 8
    return (out, total)
}

// Unpacks, and tells whether it is the data.
fn same(text_t packed, [code_t] tree, string data):bool {
    u64 longest = 0
    for code in tree {
        if code.size > longest { longest = code.size }
    }
    // For all that the next bits can be, the byte whose code they start with.
    var table = list<u8>(0, 1 << longest as num)
    for byte in 0..256 {
        var code = tree[byte]
        u64 rest = longest - code.size
        if code.size > 0 {
            for i in (code.bits << rest)..(code.bits + 1 << rest) { table[i] = byte as u8 }
        }
    }
    u64 hold = 0
    u64 held = 0
    num at = 0
    for byte in data {
        if held < longest {
            hold = hold << 32 | big_endian(*(&packed.bytes[at] as anyptr as ptr<num>)) as u64
            held += 32
            at += 4
        }
        u8 found = table[hold >> (held - longest) & (1 << longest) - 1]
        if found != byte { return false }
        held -= tree[found].size
    }
    return true
}

fn squeeze(num dice, num n, num _):num {
    var out = text(n)
    for num i = 0; i < n; i += 4 {
        // Every byte is made of two rolls.
        u64 rolls = tops(dice, &leaps[0])
        dice = leap(dice, 8)
        rolls &= rolls >> 8
        for k in 0..4 {
            out.byte((rolls >> 4 & 15) as u8)
            rolls >>= 16
        }
    }
    out.len = n
    var data = out.view()
    var tree = plant(data)
    var (packed, total) = pack(data, tree)
    return same(packed, tree, data) ? packed.hash() ^ total : 0
}
