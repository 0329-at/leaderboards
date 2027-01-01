mod jobs

// A regular expression as a machine: it reads a byte and is in another state. A state stands for a set of places in the
// pattern, one bit for each place where the text read so far can end.
type regex_t = struct {
    string pattern
    int at
    u64 places
    u64 last
    [u64;64] follow
    [u64;128] fits
    [u64;64] states
    [[u8;128];64] next
}

type piece_t = struct {
    u64 first
    u64 last
}

fn has(u64 set, int place):bool { return (set >> place as u64 & 1) > 0 }

// What b starts with can come behind what a ends with.
fn regex_t.link(*self, u64 a, u64 b) {
    for i in 0..64 {
        if has(a, i) { self.follow[i] |= b }
    }
}

fn regex_t.take(*self):u8 {
    self.at += 1
    return self.pattern[self.at - 1]
}

// What stands between two brackets: rows of pieces with a bar between them. A piece is a class, one byte or such a group, and maybe a plus.
fn regex_t.group(*self):piece_t {
    var all = piece_t{}
    var row = piece_t{}
    for true {
        u8 c = self.take()
        if c == 124 || c == 41 {
            all.first |= row.first
            all.last |= row.last
            row = piece_t{}
            if c == 41 { return all }
            continue
        }
        self.places *= 2
        var piece = piece_t{first: self.places, last: self.places}
        if c == 40 { piece = self.group() } else if c == 91 {
            for b in self.take()..(self.pattern[self.at + 1] + 1) { self.fits[b] |= piece.first }
            self.at += 3
        } else {
            if c == 92 { c = self.take() }
            self.fits[c] |= piece.first
        }
        if self.pattern[self.at] == 43 {
            self.link(piece.last, piece.first)
            self.at += 1
        }
        self.link(row.last, piece.first)
        if row.first == 0 { row.first = piece.first }
        row.last = piece.last
    }
    return all
}

fn compile(string pattern):ptr<regex_t> {
    var regex = pool.new(regex_t{pattern: pattern, at: 1, places: 1})
    var all = regex.group()
    regex.last = all.last
    int count = 1
    for int state = 0; state < count; state += 1 {
        u64 follow = all.first
        for i in 0..64 {
            // Behind a match everything starts over.
            if has(regex.states[state], i) && (regex.states[state] & all.last) == 0 { follow |= regex.follow[i] }
        }
        for c in 0..128 {
            regex.states[count] = follow & regex.fits[c]
            int to = 0
            for regex.states[to] != regex.states[count] { to += 1 }
            regex.next[state][c] = to as u8
            if to == count { count += 1 }
        }
    }
    return regex
}

fn letter(num dice, num n):text_t {
    [string;3] ends = ['.com', '.org', '.net']
    var out = text(n * 24)
    for i in 0..n {
        if i > 0 { out.byte(32) }
        num kind = dice.roll() >> 30
        out.word(dice.word())
        if kind % 2 == 0 { out.number(dice.roll() >> 20 & 255) }
        if kind < 3 {
            out.byte(64)
            out.word(dice.word())
            out.put(kind == 2 ? '.xyz' : ends[dice.roll() % 3])
        }
    }
    return out
}

fn regex(num seed, num n, num _):num {
    var out = letter(seed, n)
    var regex = compile('([a-z]+[0-9]+@[a-z]+\\.(com|org|net))')
    num total = 0
    num state = 0
    for i in 0..out.len {
        state = regex.next[state][out.at[i]] as num
        if (regex.states[state] & regex.last) > 0 { total = fold(total, i + 1) }
    }
    return total
}
