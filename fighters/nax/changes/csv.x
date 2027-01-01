mod jobs

import libc

// One cell and the byte that ends it. A cell with quotes, commas or ends of lines in it stands in quotes, its own ones twice.
fn text_t.cell(*self, string cell, u8 end) {
    bool quoted = libc.strpbrk(cell.to_cstr(), '",\n'.to_cstr()) != null
    if quoted { self.push(QUOTE) }
    for c in cell {
        if c == QUOTE { self.push(c) }
        self.push(c)
    }
    if quoted { self.push(QUOTE) }
    self.push(end)
}

// Reads a cell and the byte that ends it.
fn reader_t.cell(*self):string {
    var cell = text(32)
    bool quoted = false
    for true {
        u8 c = self.take()
        if c == QUOTE {
            quoted = !quoted
            // The second one of two is part of the cell.
            if quoted && self.text[self.at - 2] == QUOTE { cell.push(c) }
        } else if quoted || c != COMMA && c != NEWLINE {
            cell.push(c)
        } else {
            return cell.view()
        }
    }
    return ''
}

fn csv(num dice, num n, num _):num {
    [string;4] cities = ['cairo', 'lima', 'oslo', 'tokyo']
    var out = text(n * 40 + 32)
    out.put('city,note,amount\n')
    for i in 0..n {
        out.cell(cities[dice.roll() >> 30], COMMA)
        num quoted = dice.roll() >> 31
        var note = text(32)
        note.word(dice.word())
        if quoted > 0 {
            note.put(', "')
            note.word(dice.word())
            note.push(QUOTE)
        }
        out.cell(note.view(), COMMA)
        num amount = dice.roll() >> 20
        if dice.roll() >> 29 == 0 { out.put('n/a') } else { out.number(amount) }
        out.push(NEWLINE)
    }
    var reader = reader_t{text: out.view()}
    reader.until(NEWLINE)
    // One for each city.
    var sums = list<num>(0, 4)
    for row in 0..n {
        string city = reader.cell()
        string note = reader.cell()
        string amount = reader.cell()
        if amount == 'n/a' {
            sums.push(row + 1)
            continue
        }
        for i in 0..4 {
            if city == cities[i] { sums[i] += note.len() as num + libc.atol(amount.to_cstr()) as num }
        }
    }
    num total = 0
    for sum in sums { total = fold(total, sum) }
    return total
}
