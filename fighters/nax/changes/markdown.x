mod jobs

const HASH = 35
const AND = 38
const LESS = 60
const MORE = 62
const TICK = 96

fn text_t.marked(*self, string mark, u64 word) {
    self.put(mark)
    self.word(word)
    self.put(mark)
}

fn text_t.phrase(*self, ptr<num> dice) {
    for i in 0..(3 + (dice.roll() >> 29)) {
        if i > 0 { self.byte(SPACE) }
        match dice.roll() >> 28 {
            0 -> self.marked('**', dice.word())
            1 -> self.marked('`', dice.word())
            2 -> self.byte(LESS)
            3 -> self.byte(AND)
            _ -> self.word(dice.word())
        }
    }
}

fn document(num dice, num blocks):text_t {
    var out = text(blocks * 128)
    for i in 0..blocks {
        num kind = dice.roll() >> 29
        if kind == 0 {
            for level in 0..(1 + (dice.roll() >> 30) % 3) { out.byte(HASH) }
            out.byte(SPACE)
        } else if kind < 4 {
            out.put('- ')
        }
        if kind == 5 {
            for cell in 0..(2 + (dice.roll() >> 31)) {
                out.put('| ')
                out.phrase(&dice)
                out.byte(SPACE)
            }
            out.byte(BAR)
        } else if kind != 4 { out.phrase(&dice) }
        out.byte(NEWLINE)
    }
    return out
}

fn text_t.tag(*self, string start, string name) {
    self.put(start)
    self.put(name)
    self.byte(MORE)
}

// A line of the page, with its tag around it.
fn text_t.element(*self, string name, [u8] line) {
    self.tag('<', name)
    bool bold = false
    bool code = false
    for int i = 0; i < line.len(); i += 1 {
        u8 c = line[i]
        if c == STAR && line[i + 1] == STAR {
            bold = !bold
            self.put(bold ? '<b>' : '</b>')
            i += 1
        } else if c == TICK {
            code = !code
            self.put(code ? '<code>' : '</code>')
        } else if c == LESS {
            self.put('&lt;')
        } else if c == AND {
            self.put('&amp;')
        } else {
            self.byte(c)
        }
    }
    self.tag('</', name)
}

fn render(text_t page):text_t {
    // One more empty line closes the list that is still open at the end.
    page.byte(NEWLINE)
    var out = text(page.len * 4)
    string inside = ''
    num start = 0
    for start < page.len {
        num end = start
        for page.bytes[end] != NEWLINE { end += 1 }
        u8 first = page.bytes[start]
        string around = first == DASH ? 'ul' : first == BAR ? 'table' : ''
        if around != inside {
            if inside != '' {
                out.tag('</', inside)
                out.byte(NEWLINE)
            }
            if around != '' {
                out.tag('<', around)
                out.byte(NEWLINE)
            }
            inside = around
        }
        if first == DASH {
            out.element('li', page.bytes[(start + 2)..end])
        } else if first == HASH {
            [string;3] names = ['h1', 'h2', 'h3']
            num level = 0
            for page.bytes[start + level + 1] == HASH { level += 1 }
            out.element(names[level], page.bytes[(start + level + 2)..end])
        } else if first == BAR {
            out.put('<tr>')
            num cell = start + 2
            for i in cell..end {
                if page.bytes[i] == BAR {
                    out.element('td', page.bytes[cell..(i - 1)])
                    cell = i + 2
                }
            }
            out.put('</tr>')
        } else if end > start {
            out.element('p', page.bytes[start..end])
        }
        if end > start { out.byte(NEWLINE) }
        start = end + 1
    }
    return out
}

fn markdown(num seed, num blocks, num _):num {
    var out = render(document(seed, blocks))
    return out.hash()
}
