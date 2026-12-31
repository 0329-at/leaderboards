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
	mut listed := false
	for line in text.split('\n') {
		item := line.starts_with('- ')
		if item != listed {
			out.writeln(if item { '<ul>' } else { '</ul>' })
			listed = item
		}
		if item {
			out.writeln('<li>${inline(line[2..])}</li>')
		} else if line.starts_with('#') {
			hashes, title := line.split_once(' ') or { continue }
			out.writeln('<h${hashes.len}>${inline(title)}</h${hashes.len}>')
		} else if line != '' {
			out.writeln('<p>${inline(line)}</p>')
		}
	}
	if listed {
		out.writeln('</ul>')
	}
	return out.str()
}

fn markdown(seed u32, blocks u32) u32 {
	return fnv(render(document(seed, blocks)))
}
