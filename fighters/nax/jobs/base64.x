mod jobs

// The last one fills up the end.
const DIGITS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/='

// Three bytes are four digits of six bits each.
fn encode(text_t data):text_t {
    var out = text(data.len * 2 + 4)
    data.bytes[data.len] = 0
    for i in 0..((data.len + 2) / 3 * 4) {
        // The two bytes that this digit is in.
        num at = i * 3 / 4
        num two = data.bytes[at] as num << 8 | data.bytes[at + 1] as num
        num digit = two >> (10 - i * 6 % 8) & 63
        if i * 3 > data.len * 4 { digit = 64 }
        out.byte(DIGITS[digit])
    }
    return out
}

fn decode(text_t code):text_t {
    var out = text(code.len)
    num bits = 0
    for i in 0..code.len {
        num digit = 0
        for DIGITS[digit] != code.bytes[i] { digit += 1 }
        bits = bits << 6 | digit
        // Every digit but the first of four ends a byte.
        if i % 4 > 0 && digit < 64 { out.byte((bits >> 6 - i % 4 * 2) as u8) }
    }
    return out
}

fn base64(num dice, num n, num _):num {
    var data = text(n)
    for i in 0..n { data.byte((dice.roll() >> 24) as u8) }
    var code = encode(data)
    return decode(code).view() == data.view() ? code.hash() : 0
}
