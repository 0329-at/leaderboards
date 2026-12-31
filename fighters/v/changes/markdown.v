module jobs

import strings

fn (mut d Dice) phrase() string {
	mut parts := []string{}
	for _ in 0 .. 3 + d.roll() >> 29 {
		parts << match d.roll() >> 28 {
			0 { '**${d.word()}**' }
			1 { '`${d.word()}`' }
			2 { '<' }
			3 { '&' }
			else { d.word() }
		}
	}
	return parts.join(' ')
}

fn document(seed u32, blocks u32) string {
	mut d := Dice{seed}
	mut lines := []string{}
	for _ in 0 .. blocks {
		lines << match d.roll() >> 29 {
			0 {
				level := 1 + (d.roll() >> 30) % 3
				'#'.repeat(int(level)) + ' ' + d.phrase()
			}
			1, 2, 3 { '- ' + d.phrase() }
			4 { '' }
			5 { '| ' + []string{len: int(2 + d.roll() >> 31), init: d.phrase()}.join(' | ') + ' |' }
			else { d.phrase() }
		}
	}
	return lines.join('\n')
}

fn inline(text string) string {
	mut out := strings.new_builder(text.len * 2)
	mut bold, mut code := false, false
	for i := 0; i < text.len; i++ {
		match text[i] {
			`*` {
				out.write_string(if bold { '</b>' } else { '<b>' })
				bold = !bold
				i++
			}
			`\`` {
				out.write_string(if code { '</code>' } else { '<code>' })
				code = !code
			}
			`<` {
				out.write_string('&lt;')
			}
			`&` {
				out.write_string('&amp;')
			}
			else {
				out.write_u8(text[i])
			}
		}
	}
	return out.str()
}

fn render(text string) string {
	mut out := strings.new_builder(text.len * 2)
	mut inside := ''
	for line in text.split('\n') {
		around := match true {
			line.starts_with('- ') { 'ul' }
			line.starts_with('| ') { 'table' }
			else { '' }
		}
		if around != inside {
			if inside != '' {
				out.writeln('</${inside}>')
			}
			if around != '' {
				out.writeln('<${around}>')
			}
			inside = around
		}
		if around == 'ul' {
			out.writeln('<li>${inline(line[2..])}</li>')
		} else if around == 'table' {
			cells := line[2..line.len - 2].split(' | ').map('<td>${inline(it)}</td>')
			out.writeln('<tr>${cells.join('')}</tr>')
		} else if line.starts_with('#') {
			hashes, title := line.split_once(' ') or { continue }
			out.writeln('<h${hashes.len}>${inline(title)}</h${hashes.len}>')
		} else if line != '' {
			out.writeln('<p>${inline(line)}</p>')
		}
	}
	if inside != '' {
		out.writeln('</${inside}>')
	}
	return out.str()
}

fn markdown(seed u32, blocks u32) u32 {
	return fnv(render(document(seed, blocks)))
}
