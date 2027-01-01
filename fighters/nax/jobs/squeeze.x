mod jobs

type leaf_t = struct {
    u64 count
    u64 bits
    u64 size
    [num;2] children
}

// The rarest one, of equal ones the first. None at all is no candidate: 0 - 1 is a lot.
fn rarest([leaf_t] tree):num {
    num best = 0
    for i in 1..511 {
        if tree[i].count - 1 < tree[best].count - 1 { best = i as num }
    }
    return best
}

fn text_t.four(*self, u64 bytes) {
    store<num>(&self.at[0] as anyptr, self.len, turned(bytes as num))
    self.len += 4
}

fn squeeze(num dice, num n, num _):num {
    // The first 256 are the bytes, behind them comes what is made of two others.
    var tree = room<leaf_t>(leaf_t{}, 511)
    var data = text(n)
    for num i = 0; i < n; i += 4 {
        u64 four = tops(dice, &leaps[0])
        dice = leap(dice, 8)
        four &= four >> 8
        for k in 0..4 {
            data.byte((four >> 4 & 15) as u8)
            four >>= 16
        }
    }
    data.len = n
    num top = 255
    for byte in data.view() {
        if tree[byte].count == 0 { top += 1 }
        tree[byte].count += 1
    }
    for made in 256..top {
        num a = rarest(tree)
        u64 count = tree[a].count
        tree[a].count = 0
        num b = rarest(tree)
        tree[made] = leaf_t{count: count + tree[b].count, children: [a, b]}
        tree[b].count = 0
    }
    u64 longest = 0
    for num i = top - 1; i > 255; i -= 1 {
        for side in 0..2 {
            var child = &tree[tree[i].children[side]]
            child.bits = tree[i].bits * 2 + side as u64
            child.size = tree[i].size + 1
            if child.size > longest { longest = child.size }
        }
    }
    // Pack, 32 bits at once.
    var packed = text(n * 4)
    u64 hold = 0
    u64 held = 0
    for byte in data.view() {
        var leaf = &tree[byte]
        hold = hold << leaf.size | leaf.bits
        held += leaf.size
        if held >= 32 {
            held -= 32
            packed.four(hold >> held)
        }
    }
    num total = packed.len * 8 + held as num
    packed.four(hold << (32 - held))
    // Unpack. The table has all that the next bits can be, and says which byte they start with.
    var table = room<u8>(0, 1 << longest as num)
    for byte in 0..256 {
        var leaf = tree[byte]
        u64 rest = longest - leaf.size
        if leaf.size > 0 {
            for i in (leaf.bits << rest)..(leaf.bits + 1 << rest) { table[i] = byte as u8 }
        }
    }
    held = 0
    num at = 0
    for byte in data.view() {
        if held < longest {
            hold = hold << 32 | turned(*(&packed.at[at] as anyptr as ptr<num>)) as u64
            held += 32
            at += 4
        }
        u8 found = table[hold >> (held - longest) & (1 << longest) - 1]
        if found != byte { return 0 }
        held -= tree[found].size
    }
    packed.len = (total + 7) / 8
    return packed.hash() ^ total
}
