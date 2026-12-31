use std.str
use jobs.kit.{Dice, MASK}

fn sheet(seed: i64, terms: i64) -> str {
    var dice = Dice.new(seed)
    var sb = StringBuilder.with_capacity(terms * 8)
    var depth: i64 = 0
    for i in 0..terms {
        if i > 0 {
            let op = match (dice.roll() >> 28) & 3 {
                0 => " + ",
                1 => " - ",
                2 => " * ",
                _ => " / ",
            }
            sb.push_str(op)
        }
        if (dice.roll() >> 30) == 0 && depth < 8 {
            sb.push_byte(40)
            depth += 1
        }
        let value = dice.roll()
        if (value >> 28) != 0 {
            sb.push_str(str.from_i64((value >> 8) & 65535))
        } else {
            sb.push_byte(120)
        }
        if (dice.roll() >> 30) == 0 && depth > 0 {
            sb.push_byte(41)
            depth -= 1
        }
    }
    for _ in 0..depth {
        sb.push_byte(41)
    }
    sb.finish()
}

struct Parser {
    text: str,
    len: i64,
    at: i64,
    x: i64,
}

impl Parser {
    fn peek(mut self) -> i64 {
        while self.at < self.len && str.byte_at(self.text, self.at) == 32 {
            self.at += 1
        }
        if self.at < self.len { str.byte_at(self.text, self.at) } else { 0 }
    }

    fn factor(mut self) -> i64 throws i64 {
        let c = self.peek()
        if c == 120 {
            self.at += 1
            return self.x
        }
        if c == 40 {
            self.at += 1
            let value = self.expression()?
            let _ = self.peek()
            self.at += 1
            return value
        }
        var num: i64 = 0
        while self.at < self.len {
            let ch = str.byte_at(self.text, self.at)
            if ch < 48 || ch > 57 { break }
            num = num * 10 + (ch - 48)
            self.at += 1
        }
        num
    }

    fn term(mut self) -> i64 throws i64 {
        var value = self.factor()?
        while true {
            let c = self.peek()
            if c == 42 {
                self.at += 1
                value = (value * self.factor()?) & MASK
            } else if c == 47 {
                self.at += 1
                let rhs = self.factor()?
                check rhs != 0 else throw 1
                value = value / rhs
            } else {
                break
            }
        }
        value
    }

    fn expression(mut self) -> i64 throws i64 {
        var value = self.term()?
        while true {
            let c = self.peek()
            if c == 43 {
                self.at += 1
                value = (value + self.term()?) & MASK
            } else if c == 45 {
                self.at += 1
                value = (value - self.term()?) & MASK
            } else {
                break
            }
        }
        value
    }
}

pub fn run(seed: i64, terms: i64, rounds: i64) -> i64 {
    let text = sheet(seed, terms)
    let len = str.len(text)
    var total: i64 = 0
    for r in 0..rounds {
        var p = Parser { text: text, len: len, at: 0, x: (seed + r) & MASK }
        let val = p.expression() catch _ => 57005
        total = (total * 33 + val) & MASK
    }
    total
}
