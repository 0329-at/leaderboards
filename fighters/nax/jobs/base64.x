mod jobs

const DIGITS = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

fn encode(text_t data):text_t {
    var out = text(data.len * 2 + 4)
    // The last group is filled up with zeros.
    store<num>(&data.at[0] as anyptr, data.len, 0)
    for num i = 0; i < data.len; i += 3 {
        num bits = turned(*(&data.at[i] as anyptr as ptr<num>))
        for num k = 0; k < 4; k += 1 {
            out.byte(i + k > data.len ? 61 : DIGITS[bits >> 26])
            bits <<= 6
        }
    }
    return out
}

fn decode(text_t code):text_t {
    [num;256] values = []
    for num i = 0; i < 64; i += 1 { values[DIGITS[i]] = i }
    var out = text(code.len)
    num bits = 0
    for i in 0..code.len {
        bits = bits << 6 | values[code.at[i]]
        if i % 4 > 0 && code.at[i] != 61 { out.byte((bits >> (6 - i % 4 * 2)) as u8) }
    }
    return out
}

fn base64(num dice, num n, num _):num {
    var data = text(n)
    for i in 0..n { data.byte((dice.roll() >> 24) as u8) }
    var code = encode(data)
    var back = decode(code)
    return back.hash() == data.hash() ? code.hash() : 0
}
