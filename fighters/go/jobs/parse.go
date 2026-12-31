package jobs

import (
	"fmt"
	"strings"
)

func sheet(d *dice, terms uint32) string {
	var text strings.Builder
	open := 0
	for i := range terms {
		if i > 0 {
			fmt.Fprintf(&text, " %c ", "+-*+"[d.roll()>>28&3])
		}
		if d.roll()>>30 == 0 && open < 8 {
			text.WriteByte('(')
			open++
		}
		if value := d.roll(); value>>28 == 0 {
			text.WriteByte('x')
		} else {
			fmt.Fprint(&text, value>>8&65535)
		}
		if d.roll()>>30 == 0 && open > 0 {
			text.WriteByte(')')
			open--
		}
	}
	return text.String() + strings.Repeat(")", open)
}

type parser struct {
	text string
	at   int
	x    uint32
}

// peek skips blanks and returns the next character, or 0 at the end.
func (p *parser) peek() byte {
	for p.at < len(p.text) && p.text[p.at] == ' ' {
		p.at++
	}
	if p.at == len(p.text) {
		return 0
	}
	return p.text[p.at]
}

func (p *parser) factor() uint32 {
	switch p.peek() {
	case 'x':
		p.at++
		return p.x
	case '(':
		p.at++
		value := p.expression()
		p.peek()
		p.at++
		return value
	}
	var value uint32
	for ; p.at < len(p.text) && p.text[p.at] >= '0' && p.text[p.at] <= '9'; p.at++ {
		value = value*10 + uint32(p.text[p.at]-'0')
	}
	return value
}

func (p *parser) term() uint32 {
	value := p.factor()
	for p.peek() == '*' {
		p.at++
		value *= p.factor()
	}
	return value
}

func (p *parser) expression() uint32 {
	value := p.term()
	for {
		switch p.peek() {
		case '+':
			p.at++
			value += p.term()
		case '-':
			p.at++
			value -= p.term()
		default:
			return value
		}
	}
}

func parse(seed, terms, rounds uint32) uint32 {
	text := sheet(&dice{seed}, terms)
	var total uint32
	for r := range rounds {
		p := parser{text: text, x: seed + r}
		total = total*33 + p.expression()
	}
	return total
}
