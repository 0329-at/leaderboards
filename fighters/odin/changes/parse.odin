package jobs

import "core:fmt"
import "core:strings"

sheet :: proc(d: ^Dice, terms: u32) -> string {
	out: strings.Builder
	open := 0
	for i in 0 ..< terms {
		if i > 0 {
			signs := "+-*/"
			fmt.sbprintf(&out, " %c ", signs[roll(d) >> 28 & 3])
		}
		if roll(d) >> 30 == 0 && open < 8 {
			strings.write_byte(&out, '(')
			open += 1
		}
		if value := roll(d); value >> 28 == 0 {
			strings.write_byte(&out, 'x')
		} else {
			fmt.sbprint(&out, value >> 8 & 65535)
		}
		if roll(d) >> 30 == 0 && open > 0 {
			strings.write_byte(&out, ')')
			open -= 1
		}
	}
	for _ in 0 ..< open {
		strings.write_byte(&out, ')')
	}
	return strings.to_string(out)
}

Parser :: struct {
	text: string,
	at:   int,
	x:    u32,
	bad:  bool,
}

// Skips blanks and returns the next character, or 0 at the end.
peek :: proc(p: ^Parser) -> u8 {
	for p.at < len(p.text) && p.text[p.at] == ' ' {
		p.at += 1
	}
	return p.text[p.at] if p.at < len(p.text) else 0
}

factor :: proc(p: ^Parser) -> (value: u32) {
	switch peek(p) {
	case 'x':
		p.at += 1
		return p.x
	case '(':
		p.at += 1
		value = expression(p)
		peek(p)
		p.at += 1
		return
	}
	for p.at < len(p.text) && '0' <= p.text[p.at] && p.text[p.at] <= '9' {
		value = value * 10 + u32(p.text[p.at] - '0')
		p.at += 1
	}
	return
}

term :: proc(p: ^Parser) -> u32 {
	value := factor(p)
	for {
		switch peek(p) {
		case '*':
			p.at += 1
			value *= factor(p)
		case '/':
			p.at += 1
			if by := factor(p); by == 0 {
				p.bad = true
			} else {
				value /= by
			}
		case:
			return value
		}
	}
}

expression :: proc(p: ^Parser) -> u32 {
	value := term(p)
	for {
		switch peek(p) {
		case '+':
			p.at += 1
			value += term(p)
		case '-':
			p.at += 1
			value -= term(p)
		case:
			return value
		}
	}
}

run_parse :: proc(seed, terms, rounds: u32) -> (total: u32) {
	text := sheet(&Dice{seed}, terms)
	defer delete(text)
	for r in 0 ..< rounds {
		p := Parser{text = text, x = seed + r}
		value := expression(&p)
		total = total * 33 + (57005 if p.bad else value)
	}
	return
}
