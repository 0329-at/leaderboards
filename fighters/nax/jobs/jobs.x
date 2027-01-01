mod jobs

import allocator.arena
import allocator.types.{vec_header_t}
import arch.simd
import libc

// All numbers here wrap around at 32 bits.
pub type num = u32

// Everything a question needs comes from here, and is given back at once when the next one arrives.
ptr<arena.arena_t> pool = null

// A list of count values that all start as the given one.
fn list<T>(T value, num count):[T] { return vec<T>.alloc(pool, value, count as int) }

// The same, but not cleared: for what is written before it is read.
fn blank<T>(num count):[T] {
    var header = vec_header_t{data: pool.alloc(count as int * @sizeof(T)), length: count as int, allocator: pool}
    return header as anyptr as [T]
}

// Writes a value of any type at a byte of the memory at p.
fn store<T>(anyptr p, num at, T value) { *((p + at as anyptr) as ptr<T>) = value }

// The dice: a number that is the last roll, at first the seed. This is the roll after it.
fn roll(num dice):num { return dice * 1664525 + 1013904223 }

// Rolls, and remembers it.
fn num.roll(*self):num {
    *self = roll(*self)
    return *self
}

fn fold(num total, num x):num { return total * 31 + x }

// A roll has to wait for the one before it, unless it leaps there: k rolls ahead of x, for k from 1 to 8, is
// x * leaps[k - 1] + leaps[k + 7].
[num;16] leaps = []

fn leap(num x, num rolls):num { return x * leaps[rolls - 1] + leaps[rolls + 7] }

// The top bytes of the next eight rolls, the first in the lowest one. Leaps to all of them side by side.
#inline always
asm tops(num x, ptr<num> leaps):u64 {
    u32x4 rolls = simd.SPLAT32 x
    u32x4 a = VLD [leaps]
    u32x4 b = VLD [leaps + 16]
    u32x4 c = VLD [leaps + 32]
    u32x4 d = VLD [leaps + 48]
    a = VMUL a, rolls
    b = VMUL b, rolls
    a = VADD a, c
    b = VADD b, d
    a = simd.UNZIPODD16 a, b
    a = simd.UNZIPODD8 a, a
    u64 all = simd.GET64 a
    RET all
}

// A made-up word of 3 to 6 letters from a to p, the first in the lowest byte and their number in the highest one. Every
// letter is a roll, so they are all made at once and the ones that are too many are cut off.
fn num.word(*self):u64 {
    num x = self.roll()
    num size = 3 + (x >> 30)
    u64 letters = (tops(x, &leaps[0]) & 0x0f0f0f0f0f0f0f0f) + 0x6161616161616161
    *self = leap(x, size)
    return letters & ((1 << size as u64 * 8) - 1) | size as u64 << 56
}

// Files and networks keep the highest byte of a number in front. This turns one around, into that order or back.
fn big_endian(num x):num { return x << 24 | (x & 0xff00) << 8 | x >> 8 & 0xff00 | x >> 24 }

// Bytes that more than one job looks for.
const NEWLINE = 10
const SPACE = 32
const QUOTE = 34
const OPEN = 40
const CLOSE = 41
const STAR = 42
const PLUS = 43
const COMMA = 44
const DASH = 45
const ZERO = 48
const COLON = 58
const BAR = 124

// Text that is written from front to back.
type text_t = struct {
    [u8] bytes
    num len
}

// Empty text with room for so many bytes, and the 8 that text_t.word writes at once.
fn text(num room):text_t { return text_t{bytes: blank<u8>(room + 8)} }

fn text_t.byte(*self, u8 c) {
    self.bytes[self.len] = c
    self.len += 1
}

fn text_t.put(*self, string s) {
    libc.memcpy(&self.bytes[self.len] as anyptr, s.ref(), s.len() as u64)
    self.len += s.len() as num
}

fn text_t.word(*self, u64 word) {
    store<u64>(&self.bytes[0] as anyptr, self.len, word)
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
        self.bytes[self.len - i] = (ZERO + n % 10) as u8
        n /= 10
    }
}

// The text as a string, with a 0 behind it, as the functions of C want it.
fn text_t.view(*self):string {
    self.bytes[self.len] = 0
    var bytes = self.bytes[0..self.len]
    return *(&bytes as anyptr as ptr<string>)
}

// FNV-1a.
fn text_t.hash(*self):num {
    num hash = 2166136261
    for i in 0..self.len { hash = (hash ^ self.bytes[i] as num) * 16777619 }
    return hash
}

// Text that is read from front to back.
type reader_t = struct {
    string text
    int at
}

fn reader_t.take(*self):u8 {
    self.at += 1
    return self.text[self.at - 1]
}

// A number. Its first digit is read already.
fn reader_t.number(*self, u8 first):num {
    num value = first as num - ZERO
    for self.text[self.at] >= ZERO && self.text[self.at] < COLON { value = value * 10 + self.take() as num - ZERO }
    return value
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
    var name = libc.strsep(&line, ' '.to_cstr())
    [num;3] n = []
    for i in 0..3 { n[i] = libc.strtoul(line, &line as anyptr, 10) as num }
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
        line[8] = NEWLINE
        libc.write(1, &line as anyptr, 9)
    }
}
