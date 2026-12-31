use std.regex.{Regex}
use std.str
use jobs.kit.{Dice, MASK}

fn letter(mut dice: Dice, n: i64) -> str {
    var sb = StringBuilder.with_capacity(n * 20)
    for i in 0..n {
        if i > 0 { sb.push_byte(32) }
        let kind = dice.roll() >> 30
        sb.push_str(dice.word())
        if kind == 0 || kind == 2 {
            sb.push_str(str.from_i64((dice.roll() >> 20) & 255))
        }
        if kind < 3 {
            sb.push_byte(64)
            sb.push_str(dice.word())
            sb.push_byte(46)
            if kind == 2 {
                sb.push_str("xyz")
            } else {
                let tld = match dice.roll() % 3 {
                    0 => "com",
                    1 => "org",
                    _ => "net",
                }
                sb.push_str(tld)
            }
        }
    }
    sb.finish()
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    let text = letter(mut dice, n)
    let pat = Regex.compile(re"[a-z]+[0-9]+@[a-z]+\.(com|org|net)")
    let parts = pat.split(text)
    let matches = pat.find_all(text)
    var total: i64 = 0
    var pos: i64 = 0
    for i in 0..matches.len() {
        pos += str.len(parts.get(i)) + str.len(matches.get(i))
        total = (total * 31 + pos) & MASK
    }
    total
}
