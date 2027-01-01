mod jobs

fn text_t.phrase(*self, ptr<num> dice) {
    for i in 0..(3 + (dice.roll() >> 29)) {
        if i > 0 { self.byte(32) }
        num dress = dice.roll() >> 28
        string mark = match dress {
            0 -> '**'
            1 -> '`'
            2 -> '<'
            3 -> '&'
            _ -> ''
        }
        self.put(mark)
        if dress < 2 || dress > 3 { self.word(dice.word()) }
        if dress < 2 { self.put(mark) }
    }
}

fn document(num dice, num blocks):text_t {
    var out = text(blocks * 128)
    for i in 0..blocks {
        if i > 0 { out.byte(10) }
        num kind = dice.roll() >> 29
        if kind == 0 {
            for level in 0..(1 + (dice.roll() >> 30) % 3) { out.byte(35) }
            out.byte(32)
        } else if kind < 4 { out.put('- ') }
        if kind == 5 {
            for cell in 0..(2 + (dice.roll() >> 31)) {
                out.put('| ')
                out.phrase(&dice)
                out.byte(32)
            }
            out.byte(124)
        } else if kind != 4 { out.phrase(&dice) }
    }
    // The empty line at the end closes what is still open.
    out.put('\n\n')
    return out
}

// A line with its tag around it, which has the closing bracket already.
fn text_t.element(*self, string tag, [u8] line) {
    bool bold = false
    bool code = false
    self.byte(60)
    self.put(tag)
    for int i = 0; i < line.len(); i += 1 {
        u8 c = line[i]
        if c == 42 && line[i + 1] == 42 {
            bold = !bold
            self.put(bold ? '<b>' : '</b>')
            i += 1
        } else if c == 96 {
            code = !code
            self.put(code ? '<code>' : '</code>')
        } else if c == 60 { self.put('&lt;') } else if c == 38 { self.put('&amp;') } else { self.byte(c) }
    }
    self.put('</')
    self.put(tag)
}

fn render(text_t page):text_t {
    var out = text(page.len * 4)
    string inside = ''
    num at = 0
    for at < page.len {
        num end = at
        for page.at[end] != 10 { end += 1 }
        u8 first = page.at[at]
        string around = first == 45 ? 'ul>\n' : first == 124 ? 'table>\n' : ''
        if around != inside {
            if inside != '' {
                out.put('</')
                out.put(inside)
            }
            if around != '' {
                out.byte(60)
                out.put(around)
            }
            inside = around
        }
        if first == 45 { out.element('li>', page.at[(at + 2)..end]) } else if first == 35 {
            [string;3] tags = ['h1>', 'h2>', 'h3>']
            num level = 0
            for page.at[at + level + 1] == 35 { level += 1 }
            out.element(tags[level], page.at[(at + level + 2)..end])
        } else if first == 124 {
            out.put('<tr>')
            num cell = at + 2
            for i in cell..end {
                if page.at[i] == 124 {
                    out.element('td>', page.at[cell..(i - 1)])
                    cell = i + 2
                }
            }
            out.put('</tr>')
        } else if end > at { out.element('p>', page.at[at..end]) }
        if end > at { out.byte(10) }
        at = end + 1
    }
    return out
}

fn markdown(num seed, num blocks, num _):num {
    var out = render(document(seed, blocks))
    return out.hash()
}
