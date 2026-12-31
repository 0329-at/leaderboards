package jobs

import (
	"errors"
	"fmt"
	"strings"
)

func sheet(d *dice, terms uint32) string {
	var text strings.Builder
	open := 0
	for i := range terms {
		if i > 0 {
			fmt.Fprintf(&text, " %c ", "+-*/"[d.roll()>>28&3])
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

var errDivision = errors.New("division by zero")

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

func (p *parser) factor() (uint32, error) {
	switch p.peek() {
	case 'x':
		p.at++
		return p.x, nil
	case '(':
		p.at++
		value, err := p.expression()
		p.peek()
		p.at++
		return value, err
	}
	var value uint32
	for ; p.at < len(p.text) && p.text[p.at] >= '0' && p.text[p.at] <= '9'; p.at++ {
		value = value*10 + uint32(p.text[p.at]-'0')
	}
	return value, nil
}

func (p *parser) term() (uint32, error) {
	value, err := p.factor()
	for err == nil {
		sign := p.peek()
		if sign != '*' && sign != '/' {
			break
		}
		p.at++
		var by uint32
		if by, err = p.factor(); err != nil {
			break
		}
		if sign == '*' {
			value *= by
		} else if by == 0 {
			err = errDivision
		} else {
			value /= by
		}
	}
	return value, err
}

func (p *parser) expression() (uint32, error) {
	value, err := p.term()
	for err == nil {
		sign := p.peek()
		if sign != '+' && sign != '-' {
			break
		}
		p.at++
		var by uint32
		by, err = p.term()
		if sign == '+' {
			value += by
		} else {
			value -= by
		}
	}
	return value, err
}

func parse(seed, terms, rounds uint32) uint32 {
	text := sheet(&dice{seed}, terms)
	var total uint32
	for r := range rounds {
		p := parser{text: text, x: seed + r}
		value, err := p.expression()
		if err != nil {
			value = 57005
		}
		total = total*33 + value
	}
	return total
}
