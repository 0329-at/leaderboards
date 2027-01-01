mod jobs

import libc

// One cell, in quotes when it needs them, and what ends it.
fn text_t.cell(*self, text_t cell, u8 end) {
    bool quoted = false
    for c in cell.view() {
        if c == 34 || c == 44 || c == 10 { quoted = true }
    }
    if quoted { self.byte(34) }
    for c in cell.view() {
        if c == 34 { self.byte(34) }
        self.byte(c)
    }
    if quoted { self.byte(34) }
    self.byte(end)
}

// Reads the cell at self.len and goes on to the next one. Two quotes inside of quotes are one of the text.
fn text_t.read(*self):text_t {
    var cell = text(32)
    bool quoted = false
    for quoted || self.at[self.len] != 44 && self.at[self.len] != 10 {
        u8 c = self.at[self.len]
        self.len += 1
        if c == 34 { quoted = !quoted }
        if c != 34 || quoted && cell.len > 0 { cell.byte(c) }
    }
    self.len += 1
    return cell
}

fn csv(num dice, num n, num _):num {
    [string;4] cities = ['cairo', 'lima', 'oslo', 'tokyo']
    var out = text(n * 40 + 32)
    out.put('city,note,amount\n')
    for i in 0..n {
        var city = text(8)
        city.put(cities[dice.roll() >> 30])
        out.cell(city, 44)
        num quoted = dice.roll() >> 31
        var note = text(32)
        note.word(dice.word())
        if quoted > 0 {
            note.put(', "')
            note.word(dice.word())
            note.byte(34)
        }
        out.cell(note, 44)
        num amount = dice.roll() >> 20
        if dice.roll() >> 29 > 0 { out.number(amount) } else { out.put('n/a') }
        out.byte(10)
    }
    out.len = 17
    [num;4] sums = []
    var missing = room<num>(0, 0)
    for row in 1..(n + 1) {
        var city = out.read()
        var note = out.read()
        var amount = out.read()
        amount.byte(0)
        if amount.at[0] == 110 {
            missing.push(row)
            continue
        }
        for i in 0..4 {
            if city.view() == cities[i] { sums[i] += note.len + libc.atol(&amount.at[0] as libc.cstr) as num }
        }
    }
    num total = 0
    for i in 0..4 { total = fold(total, sums[i]) }
    for row in missing { total = fold(total, row) }
    return total
}
