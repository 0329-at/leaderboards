mod jobs

type person_t = struct {
    num id
    num name
    num score
    bool good
    num tags
}

fn text_t.person(*self, num id, ptr<num> dice) {
    self.put('{"id": ')
    self.number(id)
    self.put(', "name": "')
    self.word(dice.word())
    self.put('", "score": ')
    self.number(dice.roll() >> 12)
    self.put(', "good": ')
    self.put(dice.roll() >> 31 == 1 ? 'true' : 'false')
    self.put(', "tags": [')
    for i in 0..(dice.roll() >> 30) {
        if i > 0 { self.put(', ') }
        self.byte(34)
        self.word(dice.word())
        self.byte(34)
    }
    self.put(']}')
}

// Goes past the next byte that is no blank, comma or colon, and gives it. The length of the text is where the reader is.
fn text_t.next(*self):u8 {
    for true {
        u8 c = self.at[self.len]
        self.len += 1
        if c != 32 && c != 44 && c != 58 { return c }
    }
    return 0
}

// The rest of a string, without its quotes.
fn text_t.quoted(*self):string {
    num start = self.len
    for self.at[self.len] != 34 { self.len += 1 }
    self.len += 1
    return view(self.at[start..(self.len - 1)])
}

fn text_t.count(*self):num {
    num value = self.next() as num - 48
    for self.at[self.len] >= 48 && self.at[self.len] < 58 {
        value = value * 10 + self.at[self.len] as num - 48
        self.len += 1
    }
    return value
}

fn text_t.read_person(*self):person_t {
    var person = person_t{}
    for self.next() == 34 {
        var key = self.quoted()
        if key == 'id' { person.id = self.count() } else if key == 'score' { person.score = self.count() } else if key == 'name' {
            self.next()
            person.name = self.quoted().len() as num
        } else if key == 'good' {
            person.good = self.next() == 116
            self.len += person.good ? 3 : 4
        } else if key == 'tags' {
            self.next()
            for self.next() == 34 {
                self.quoted()
                person.tags += 1
            }
        }
    }
    return person
}

fn json(num dice, num n, num _):num {
    var out = text(n * 110 + 2)
    out.byte(91)
    for id in 0..n {
        if id > 0 { out.put(', ') }
        out.person(id, &dice)
    }
    out.byte(93)
    out.len = 1
    num total = 0
    for out.next() == 123 {
        var person = out.read_person()
        total = fold(total, person.id + person.name + person.tags)
        if person.good { total += person.score }
    }
    return total
}
