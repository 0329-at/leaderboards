mod jobs

import allocator.arena
import allocator.types.{vec_header_t}
import libc

// All numbers here wrap around at 32 bits.
pub type num = u32

// Everything a question needs comes from here, and is given back at once when the next one arrives.
ptr<arena.arena_t> pool = null

fn room<T>(T start, num count):[T] { return vec<T>.alloc(pool, start, count as int) }

// Writes a value of any type at a byte of the memory at p.
fn store<T>(anyptr p, num at, T value) { *((p + at as anyptr) as ptr<T>) = value }

// The dice: x is the last roll, at first the seed.
fn roll(num x):num { return x * 1664525 + 1013904223 }

fn num.roll(*self):num {
    *self = roll(*self)
    return *self
}

fn fold(num total, num x):num { return total * 31 + x }

// Going i + 1 rolls ahead at once is x * leaps[i] + leaps[i + 8].
[num;16] leaps = []

fn leap(num x, num rolls):num { return x * leaps[rolls - 1] + leaps[rolls + 7] }

#target arm64
inst SPLAT(reg32 a):(vreg d) -> { return 0x4e040c00 | (a.id << 5) | d.id }                                  // dup d.4s, a

// The odd lanes of a and then those of b. Lanes have 8 bits, or 16 with wide 1.
#target arm64
inst ODD(vreg a, vreg b, imm wide):(vreg d) -> { return 0x4e005800 | (wide.val as u32 << 22) | (b.id << 16) | (a.id << 5) | d.id }     // uzp2

#target arm64
inst LOW(vreg a):(reg64 d) -> { return 0x4e083c00 | (a.id << 5) | d.id }                                    // mov d, a.d[0]

// The top bytes of the next eight rolls, the first in the lowest one.
#inline always
asm tops(num x, ptr<num> leaps):u64 {
    u32x4 rolls = SPLAT x
    u32x4 a = VLD [leaps]
    u32x4 b = VLD [leaps + 16]
    u32x4 c = VLD [leaps + 32]
    u32x4 d = VLD [leaps + 48]
    a = VMUL a, rolls
    b = VMUL b, rolls
    a = VADD a, c
    b = VADD b, d
    a = ODD a, b, 1
    a = ODD a, a, 0
    u64 all = LOW a
    RET all
}

// A made-up word, the first letter in the lowest byte and the number of letters in the highest one.
fn num.word(*self):u64 {
    num x = roll(*self)
    num size = 3 + (x >> 30)
    u64 letters = (tops(x, &leaps[0]) & 0x0f0f0f0f0f0f0f0f) + 0x6161616161616161
    *self = leap(x, size)
    return letters & ((1 << size as u64 * 8) - 1) | size as u64 << 56
}

#target arm64
inst REV(reg32 a):(reg32 d) -> { return 0x5ac00800 | (a.id << 5) | d.id }

// The bytes in the other order, for those who want the highest one first.
#inline always
asm turned(num a):num {
    a = REV a
    RET a
}

fn fnv(num h, u8 c):num { return (h ^ c as num) * 16777619 }

const FNV = 2166136261

// Text with room for all that is written to it.
type text_t = struct {
    [u8] at
    num len
}

fn text(num room):text_t {
    var bytes = vec_header_t{data: pool.alloc((room + 8) as int), length: (room + 8) as int, allocator: pool}
    var at = bytes as anyptr as [u8]
    return text_t{at: at}
}

fn text_t.byte(*self, u8 c) {
    self.at[self.len] = c
    self.len += 1
}

fn text_t.put(*self, string s) {
    libc.memcpy(&self.at[self.len] as anyptr, s.to_cstr() as anyptr, s.len() as u64)
    self.len += s.len() as num
}

fn text_t.word(*self, u64 word) {
    store<u64>(&self.at[0] as anyptr, self.len, word)
    self.len += (word >> 56) as num
}

fn text_t.number(*self, num n) {
    num size = 1
    for num rest = n / 10; rest > 0; rest /= 10 { size += 1 }
    self.digits(n, size)
}

// The last digits of n, with zeros in front when it has less.
fn text_t.digits(*self, num n, num size) {
    self.len += size
    for i in 1..(size + 1) {
        self.at[self.len - i] = (48 + n % 10) as u8
        n /= 10
    }
}

fn text_t.view(*self):string { return view(self.at[0..self.len]) }

// The same bytes read as a string.
fn view([u8] bytes):string { return *(&bytes as anyptr as ptr<string>) }

fn text_t.hash(*self):num {
    num h = FNV
    for i in 0..self.len { h = fnv(h, self.at[i]) }
    return h
}

// Runs the one of these jobs that the question names.
macro run(ident name, ident n, ...[ident] jobs) -> {
    [syntax_t] lines = []
    for job in jobs {
        lines.push(quote { if libc.strcmp($name, $(@stringify(job)).to_cstr()) == 0 { return $job($n[0], $n[1], $n[2]) } })
    }
    return lines
}

// The answer to a question such as `life 2774813107 16 4`.
pub fn answer(libc.cstr line):num {
    if pool == null {
        pool = arena.init(1 << 23)
        num times = 1
        num plus = 0
        for i in 0..8 {
            times *= 1664525
            leaps[i] = times
            leaps[i + 8] = plus.roll()
        }
    }
    pool.reset()
    var name = libc.strtok(line, ' '.to_cstr())
    var rest = libc.strtok(null, '\n'.to_cstr())
    [num;3] n = []
    for i in 0..3 { n[i] = libc.strtoul(rest, &rest as anyptr, 10) as num }
    @run(name, n, mix, nbody, matrix, sieve, sort, words, route, life, trees, shapes, lru, snapshots, parse, vm, markdown, squeeze, regex, json, digest, csv, dates, files, base64, bigint)
    return 0
}

pub fn main() {
    [u8;64] line = []
    var input = libc.fdopen(0, 'r'.to_cstr())
    for libc.fgets(&line as libc.cstr, 64, input) != null {
        num value = answer(&line as libc.cstr)
        for i in 0..8 {
            line[i] = '0123456789abcdef'[value >> 28]
            value <<= 4
        }
        line[8] = 10
        libc.write(1, &line as anyptr, 9)
    }
}
