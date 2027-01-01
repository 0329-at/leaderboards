mod jobs

// The code of a byte: the last `size` bits of `bits`.
type code_t = struct {
    u64 bits
    u64 size
}

// Takes the part with the lowest weight out. One that is not there has the weight 0, and 0 - 1 is more than any other.
fn rarest([u64] weights):u64 {
    u64 best = 0
    for weight in weights { best = weight - 1 < best - 1 ? weight : best }
    weights[best & 511] = 0
    return best
}

// Huffman codes. The parts 0 to 255 are the bytes, and every two that are joined make a new one behind them. A weight is
// how often a part comes, and in the last nine bits its number.
fn plan(string data):[code_t] {
    var weights = list<u64>(0, 511)
    for byte in data { weights[byte] = (weights[byte] | byte as u64) + 512 }
    // The part that this one is half of, and in the last bit which half.
    var parents = list<num>(0, 511)
    num top = 256
    u64 left = rarest(weights)
    for u64 right = rarest(weights); right > 0; right = rarest(weights) {
        parents[left & 511] = top * 2
        parents[right & 511] = top * 2 + 1
        weights[top] = (left >> 9) + (right >> 9) << 9 | top as u64
        top += 1
        left = rarest(weights)
    }
    var codes = list<code_t>(code_t{}, 511)
    for num i = 510; i < 511; i -= 1 {
        var parent = codes[parents[i] / 2]
        if parents[i] > 0 { codes[i] = code_t{bits: parent.bits * 2 | parents[i] as u64 & 1, size: parent.size + 1} }
    }
    return codes
}

// The codes of all bytes one after another, and how many bits they have.
fn pack(string data, [code_t] codes):(text_t, num) {
    var out = text(data.len() as num * 2)
    u64 hold = 0
    u64 held = 0
    for byte in data {
        var code = codes[byte]
        hold = hold << code.size | code.bits
        held += code.size
        if held >= 32 {
            held -= 32
            out.eight(4, flip(hold >> held << 32))
        }
    }
    num total = out.len() as num * 8 + held as num
    out.eight((held + 7) as int / 8, flip(hold << (64 - held)))
    return (out, total)
}

// Unpacks, and tells whether it is the data.
fn same(text_t packed, [code_t] codes, string data):bool {
    u64 longest = 0
    for code in codes { longest = code.size > longest ? code.size : longest }
    // For all that the next bits can be, the byte whose code they start with, and above it how long that code is.
    var table = list<u64>(0, 1 << longest as num)
    for i in 0..256 {
        var code = codes[i]
        u64 rest = longest - code.size
        if code.size > 0 {
            for next in (code.bits << rest)..(code.bits + 1 << rest) { table[next] = code.size << 8 | i as u64 }
        }
    }
    u64 hold = 0
    u64 held = 0
    num at = 0
    for byte in data {
        if held < longest {
            hold = hold << 32 | flip(*(&packed[at] as anyptr as ptr<u64>)) >> 32
            held += 32
            at += 4
        }
        u64 found = table[hold >> (held - longest) & (1 << longest) - 1]
        if found as u8 != byte { return false }
        held -= found >> 8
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
            out.push((rolls >> 4 & 15) as u8)
            rolls >>= 16
        }
    }
    var data = out.view()[..n as int]
    var codes = plan(data)
    var (packed, total) = pack(data, codes)
    num hash = packed.view().hash()
    // The last read can start behind the codes.
    packed.eight(4, 0)
    return same(packed, codes, data) ? hash ^ total : 0
}
