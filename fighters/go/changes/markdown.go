package jobs

import (
	"fmt"
	"strings"
)

func phrase(d *dice) string {
	parts := make([]string, 3+d.roll()>>29)
	for i := range parts {
		switch dress := d.roll() >> 28; dress {
		case 0:
			parts[i] = "**" + d.word() + "**"
		case 1:
			parts[i] = "`" + d.word() + "`"
		case 2, 3:
			parts[i] = "<&"[dress-2 : dress-1]
		default:
			parts[i] = d.word()
		}
	}
	return strings.Join(parts, " ")
}

func document(d *dice, blocks uint32) string {
	lines := make([]string, blocks)
	for i := range lines {
		switch kind := d.roll() >> 29; {
		case kind == 0:
			lines[i] = strings.Repeat("#", int(1+(d.roll()>>30)%3)) + " " + phrase(d)
		case kind < 4:
			lines[i] = "- " + phrase(d)
		case kind == 5:
			cells := make([]string, 2+d.roll()>>31)
			for k := range cells {
				cells[k] = phrase(d)
			}
			lines[i] = "| " + strings.Join(cells, " | ") + " |"
		case kind > 5:
			lines[i] = phrase(d)
		}
	}
	return strings.Join(lines, "\n")
}

func inline(text string) string {
	var out strings.Builder
	bold, code := false, false
	tag := func(on *bool, name string) {
		if *on {
			out.WriteString("</" + name + ">")
		} else {
			out.WriteString("<" + name + ">")
		}
		*on = !*on
	}
	for i := 0; i < len(text); i++ {
		switch c := text[i]; {
		case strings.HasPrefix(text[i:], "**"):
			tag(&bold, "b")
			i++
		case c == '`':
			tag(&code, "code")
		case c == '<':
			out.WriteString("&lt;")
		case c == '&':
			out.WriteString("&amp;")
		default:
			out.WriteByte(c)
		}
	}
	return out.String()
}

func render(text string) string {
	var out strings.Builder
	inside := ""
	for line := range strings.SplitSeq(text, "\n") {
		around := ""
		if strings.HasPrefix(line, "- ") {
			around = "ul"
		} else if strings.HasPrefix(line, "| ") {
			around = "table"
		}
		if around != inside {
			if inside != "" {
				fmt.Fprintf(&out, "</%s>\n", inside)
			}
			if around != "" {
				fmt.Fprintf(&out, "<%s>\n", around)
			}
			inside = around
		}
		switch {
		case around == "ul":
			fmt.Fprintf(&out, "<li>%s</li>\n", inline(line[2:]))
		case around == "table":
			out.WriteString("<tr>")
			for cell := range strings.SplitSeq(line[2:len(line)-2], " | ") {
				fmt.Fprintf(&out, "<td>%s</td>", inline(cell))
			}
			out.WriteString("</tr>\n")
		case strings.HasPrefix(line, "#"):
			level := strings.IndexByte(line, ' ')
			fmt.Fprintf(&out, "<h%d>%s</h%d>\n", level, inline(line[level+1:]), level)
		case line != "":
			fmt.Fprintf(&out, "<p>%s</p>\n", inline(line))
		}
	}
	if inside != "" {
		fmt.Fprintf(&out, "</%s>\n", inside)
	}
	return out.String()
}

func markdown(seed, blocks uint32) uint32 {
	return fnv(render(document(&dice{seed}, blocks)))
}
