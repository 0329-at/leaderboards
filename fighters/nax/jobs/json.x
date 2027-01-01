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
        self.byte(QUOTE)
        self.word(dice.word())
        self.byte(QUOTE)
    }
    self.put(']}')
}

// The next byte that says something: no blank, no comma and no colon.
fn reader_t.next(*self):u8 {
    for true {
        u8 c = self.take()
        if c != SPACE && c != COMMA && c != COLON { return c }
    }
    return 0
}

// What is left of a string when its first quote is read. Nothing in here has a backslash.
fn reader_t.quoted(*self):string {
    int start = self.at
    for self.take() != QUOTE {}
    return self.text[start..(self.at - 1)]
}

fn reader_t.person(*self):person_t {
    var person = person_t{}
    for self.next() == QUOTE {
        match self.quoted() {
            'id' -> { person.id = self.number(self.next()) }
            'name' -> {
                self.next()
                person.name = self.quoted().len() as num
            }
            'score' -> { person.score = self.number(self.next()) }
            'good' -> {
                // The t of true. What is left of the word has 3 letters, or 4 after an f.
                person.good = self.next() == 116
                self.at += person.good ? 3 : 4
            }
            'tags' -> {
                self.next()
                for self.next() == QUOTE {
                    self.quoted()
                    person.tags += 1
                }
            }
            _ -> {}
        }
    }
    return person
}

fn json(num dice, num n, num _):num {
    var out = text(n * 110 + 2)
    out.put('[')
    for id in 0..n {
        if id > 0 { out.put(', ') }
        out.person(id, &dice)
    }
    out.put(']')
    var reader = reader_t{text: out.view(), at: 1}
    num total = 0
    // A brace for each of them, and the bracket at the end.
    for reader.next() == 123 {
        var person = reader.person()
        total = fold(total, person.id + person.name + person.tags)
        if person.good { total += person.score }
    }
    return total
}
