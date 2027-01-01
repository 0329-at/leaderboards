mod jobs

import libc

// One cell and the byte that ends it. A cell with quotes, commas or ends of lines in it stands in quotes, its own ones twice.
fn text_t.cell(*self, string cell, u8 end) {
    bool quoted = libc.strpbrk(cell.to_cstr(), '",\n'.to_cstr()) != null
    if quoted { self.byte(QUOTE) }
    for c in cell {
        if c == QUOTE { self.byte(QUOTE) }
        self.byte(c)
    }
    if quoted { self.byte(QUOTE) }
    self.byte(end)
}

// Reads a cell and the byte that ends it.
fn reader_t.cell(*self):text_t {
    var cell = text(32)
    bool quoted = false
    for true {
        u8 c = self.take()
        if !quoted && (c == COMMA || c == NEWLINE) { return cell }
        if c != QUOTE {
            cell.byte(c)
        } else if quoted && self.text[self.at] == QUOTE {
            cell.byte(self.take())
        } else {
            quoted = !quoted
        }
    }
    return cell
}

fn csv(num dice, num n, num _):num {
    [string;4] cities = ['cairo', 'lima', 'oslo', 'tokyo']
    string header = 'city,note,amount\n'
    var out = text(n * 40 + 32)
    out.put(header)
    for i in 0..n {
        out.cell(cities[dice.roll() >> 30], COMMA)
        num quoted = dice.roll() >> 31
        var note = text(32)
        note.word(dice.word())
        if quoted > 0 {
            note.put(', "')
            note.word(dice.word())
            note.put('"')
        }
        out.cell(note.view(), COMMA)
        num amount = dice.roll() >> 20
        out.number(amount)
        out.byte(NEWLINE)
    }
    var reader = reader_t{text: out.view(), at: header.len()}
    [num;4] sums = []
    for row in 0..n {
        var city = reader.cell()
        var note = reader.cell()
        var amount = reader.cell()
        for i in 0..4 {
            if city.view() == cities[i] { sums[i] += note.len + libc.atol(amount.view().to_cstr()) as num }
        }
    }
    num total = 0
    for i in 0..4 { total = fold(total, sums[i]) }
    return total
}
