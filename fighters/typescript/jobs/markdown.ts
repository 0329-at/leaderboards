import { Dice, fnv } from './kit.ts'

const phrase = (dice: Dice) => {
  const parts: string[] = []
  for (let k = 3 + (dice.roll() >>> 29); k > 0; k--) {
    const dress = dice.roll() >>> 28
    if (dress === 0) parts.push(`**${dice.word()}**`)
    else if (dress === 1) parts.push(`\`${dice.word()}\``)
    else parts.push(dress < 4 ? '<&'[dress - 2] : dice.word())
  }
  return parts.join(' ')
}

const write = (dice: Dice, blocks: number) => {
  const lines: string[] = []
  for (let i = 0; i < blocks; i++) {
    const kind = dice.roll() >>> 29
    if (kind === 0) lines.push(`${'#'.repeat(1 + ((dice.roll() >>> 30) % 3))} ${phrase(dice)}`)
    else if (kind < 4) lines.push(`- ${phrase(dice)}`)
    else lines.push(kind === 4 ? '' : phrase(dice))
  }
  return lines.join('\n')
}

const inline = (text: string) => {
  let out = ''
  let bold = false
  let code = false
  for (let at = 0; at < text.length; at++) {
    const c = text[at]
    if (c === '*' && text[at + 1] === '*') {
      bold = !bold
      out += bold ? '<b>' : '</b>'
      at++
    } else if (c === '`') {
      code = !code
      out += code ? '<code>' : '</code>'
    } else if (c === '<') out += '&lt;'
    else if (c === '&') out += '&amp;'
    else out += c
  }
  return out
}

const render = (text: string) => {
  let out = ''
  let listed = false
  for (const line of text.split('\n')) {
    const item = line.startsWith('- ')
    if (item !== listed) {
      out += item ? '<ul>\n' : '</ul>\n'
      listed = item
    }
    if (item) out += `<li>${inline(line.slice(2))}</li>\n`
    else if (line.startsWith('#')) {
      const level = line.indexOf(' ')
      out += `<h${level}>${inline(line.slice(level + 1))}</h${level}>\n`
    } else if (line) out += `<p>${inline(line)}</p>\n`
  }
  return listed ? `${out}</ul>\n` : out
}

export const markdown = (seed: number, blocks: number) => fnv(render(write(new Dice(seed), blocks)))
