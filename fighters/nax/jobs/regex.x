mod jobs

const CLASS = 91
const ESCAPE = 92

// A place in the pattern that reads one byte: the bytes that fit, from first to last, and a bit for every place that
// can stand in front of it.
type spot_t = struct {
    u8 first
    u8 last
    u64 before
}

// A pattern as a machine: it is in a state, reads a byte and is in the next one.
type regex_t = struct {
    string pattern
    int at
    [spot_t] spots
    // The places that end a match.
    u64 ends
    // The places where the text read so far can be.
    [u64;64] states
    [[u8;128];64] next
}

fn regex_t.take(*self):u8 {
    self.at += 1
    return self.pattern[self.at - 1]
}

// Reads up to the closing bracket: rows of places with a bar between them. A place is a byte or a class such as [a-z],
// maybe with a plus. Takes the places in front of the group and gives the ones that can end it.
fn regex_t.group(*self, u64 before):u64 {
    u64 ends = 0
    u64 now = before
    for true {
        u8 first = self.take()
        if first == CLOSE { return ends | now }
        if first == OPEN {
            now = self.group(now)
        } else if first == BAR {
            ends |= now
            now = before
        } else {
            if first == CLASS || first == ESCAPE { first = self.take() }
            u8 last = first
            if self.pattern[self.at] == DASH {
                last = self.pattern[self.at + 1]
                self.at += 3
            }
            u64 spot = 1 << self.spots.len() as u64
            if self.pattern[self.at] == PLUS {
                now |= spot
                self.at += 1
            }
            self.spots.push(spot_t{first: first, last: last, before: now})
            now = spot
        }
    }
    return 0
}

// The machine for a pattern that stands in brackets.
fn compile(string pattern):regex_t {
    // Place 0 is the start, which reads nothing.
    var regex = regex_t{pattern: pattern, at: 1, spots: list<spot_t>(spot_t{}, 1), states: [1]}
    regex.ends = regex.group(1)
    int count = 1
    for int state = 0; state < count; state += 1 {
        // Behind a match everything starts over.
        u64 before = (regex.states[state] & regex.ends) > 0 ? 1 : regex.states[state]
        [u64;128] after = []
        for i in 1..regex.spots.len() {
            var spot = regex.spots[i]
            if (spot.before & before) > 0 {
                for c in spot.first..(spot.last + 1) { after[c] |= 1 << i as u64 }
            }
        }
        for c in 0..128 {
            // A match can start anywhere.
            regex.states[count] = after[c] | 1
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
        if i > 0 { out.byte(SPACE) }
        num kind = dice.roll() >> 30
        out.word(dice.word())
        if kind % 2 == 0 { out.number(dice.roll() >> 20 & 255) }
        if kind < 3 {
            out.put('@')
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
        state = regex.next[state][out.bytes[i]] as num
        if (regex.states[state] & regex.ends) > 0 { total = fold(total, i + 1) }
    }
    return total
}
