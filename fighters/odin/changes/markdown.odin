package jobs

import "core:fmt"
import "core:strings"

phrase :: proc(out: ^strings.Builder, d: ^Dice) {
	n := 3 + roll(d) >> 29
	for i in 0 ..< n {
		if i > 0 {
			strings.write_byte(out, ' ')
		}
		switch roll(d) >> 28 {
		case 0:
			fmt.sbprintf(out, "**%s**", word(d))
		case 1:
			fmt.sbprintf(out, "`%s`", word(d))
		case 2:
			strings.write_byte(out, '<')
		case 3:
			strings.write_byte(out, '&')
		case:
			strings.write_string(out, word(d))
		}
	}
}

document :: proc(d: ^Dice, blocks: u32) -> string {
	out: strings.Builder
	for i in 0 ..< blocks {
		if i > 0 {
			strings.write_byte(&out, '\n')
		}
		switch roll(d) >> 29 {
		case 0:
			fmt.sbprintf(&out, "%s ", strings.repeat("#", int(1 + roll(d) >> 30 % 3), context.temp_allocator))
		case 1 ..= 3:
			strings.write_string(&out, "- ")
		case 4:
			continue
		case 5:
			more := roll(d) >> 31
			strings.write_string(&out, "| ")
			phrase(&out, d)
			for _ in 0 ..= more {
				strings.write_string(&out, " | ")
				phrase(&out, d)
			}
			strings.write_string(&out, " |")
			continue
		}
		phrase(&out, d)
	}
	return strings.to_string(out)
}

inline :: proc(out: ^strings.Builder, text: string) {
	bold, code := false, false
	for i := 0; i < len(text); i += 1 {
		switch c := text[i]; {
		case strings.has_prefix(text[i:], "**"):
			strings.write_string(out, "</b>" if bold else "<b>")
			bold = !bold
			i += 1
		case c == '`':
			strings.write_string(out, "</code>" if code else "<code>")
			code = !code
		case c == '<':
			strings.write_string(out, "&lt;")
		case c == '&':
			strings.write_string(out, "&amp;")
		case:
			strings.write_byte(out, c)
		}
	}
}

wrap :: proc(out: ^strings.Builder, tag, text: string) {
	fmt.sbprintf(out, "<%s>", tag)
	inline(out, text)
	fmt.sbprintf(out, "</%s>", tag)
}

render :: proc(text: string) -> string {
	out: strings.Builder
	text, inside := text, ""
	for line in strings.split_by_byte_iterator(&text, '\n') {
		item, row := strings.has_prefix(line, "- "), strings.has_prefix(line, "| ")
		around := "ul" if item else "table" if row else ""
		if around != inside {
			if inside != "" {
				fmt.sbprintf(&out, "</%s>\n", inside)
			}
			if around != "" {
				fmt.sbprintf(&out, "<%s>\n", around)
			}
			inside = around
		}
		if line == "" {
			continue
		}
		if item {
			wrap(&out, "li", line[2:])
		} else if row {
			strings.write_string(&out, "<tr>")
			cells := line[2:len(line) - 2]
			for cell in strings.split_iterator(&cells, " | ") {
				wrap(&out, "td", cell)
			}
			strings.write_string(&out, "</tr>")
		} else if strings.has_prefix(line, "#") {
			level := strings.index_byte(line, ' ')
			wrap(&out, fmt.tprintf("h%d", level), line[level + 1:])
		} else {
			wrap(&out, "p", line)
		}
		strings.write_byte(&out, '\n')
	}
	if inside != "" {
		fmt.sbprintf(&out, "</%s>\n", inside)
	}
	return strings.to_string(out)
}

run_markdown :: proc(seed, blocks, _: u32) -> u32 {
	text := document(&Dice{seed}, blocks)
	defer delete(text)
	html := render(text)
	defer delete(html)
	return fnv(html)
}
