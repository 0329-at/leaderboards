module jobs

import strings

fn sheet(seed u32, terms u32) string {
	mut d := Dice{seed}
	mut text := strings.new_builder(1024)
	mut open := 0
	for i in 0 .. terms {
		if i > 0 {
			text.write_string([' + ', ' - ', ' * ', ' / '][d.roll() >> 28 & 3])
		}
		if d.roll() >> 30 == 0 && open < 8 {
			text.write_string('(')
			open++
		}
		value := d.roll()
		text.write_string(if value >> 28 == 0 { 'x' } else { '${value >> 8 & 65535}' })
		if d.roll() >> 30 == 0 && open > 0 {
			text.write_string(')')
			open--
		}
	}
	return text.str() + ')'.repeat(open)
}

struct Parser {
	text string
	x    u32
mut:
	at int
}

// peek skips blanks and returns the next character, or 0 at the end.
fn (mut p Parser) peek() u8 {
	for p.text[p.at] or { 0 } == ` ` {
		p.at++
	}
	return p.text[p.at] or { 0 }
}

fn (mut p Parser) factor() !u32 {
	match p.peek() {
		`x` {
			p.at++
			return p.x
		}
		`(` {
			p.at++
			value := p.expression()!
			p.peek()
			p.at++
			return value
		}
		else {
			mut value := u32(0)
			for p.at < p.text.len && p.text[p.at].is_digit() {
				value = value * 10 + p.text[p.at] - `0`
				p.at++
			}
			return value
		}
	}
}

fn (mut p Parser) term() !u32 {
	mut value := p.factor()!
	for {
		match p.peek() {
			`*` {
				p.at++
				value *= p.factor()!
			}
			`/` {
				p.at++
				by := p.factor()!
				if by == 0 {
					return error('division by zero')
				}
				value /= by
			}
			else {
				break
			}
		}
	}
	return value
}

fn (mut p Parser) expression() !u32 {
	mut value := p.term()!
	for {
		match p.peek() {
			`+` {
				p.at++
				value += p.term()!
			}
			`-` {
				p.at++
				value -= p.term()!
			}
			else {
				break
			}
		}
	}
	return value
}

fn parse(seed u32, terms u32, rounds u32) u32 {
	text := sheet(seed, terms)
	mut total := u32(0)
	for r in 0 .. rounds {
		mut p := Parser{
			text: text
			x:    seed + r
		}
		total = total * 33 + p.expression() or { 57005 }
	}
	return total
}
