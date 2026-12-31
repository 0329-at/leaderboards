import { Dice } from './kit.ts'

const sheet = (dice: Dice, terms: number) => {
  let text = ''
  let open = 0
  for (let i = 0; i < terms; i++) {
    if (i) text += ` ${'+-*+'[(dice.roll() >>> 28) & 3]} `
    if (dice.roll() >>> 30 === 0 && open < 8) {
      text += '('
      open++
    }
    const value = dice.roll()
    text += value >>> 28 === 0 ? 'x' : (value >>> 8) & 65535
    if (dice.roll() >>> 30 === 0 && open) {
      text += ')'
      open--
    }
  }
  return text + ')'.repeat(open)
}

class Parser {
  text: string
  at = 0
  x: number

  constructor(text: string, x: number) {
    this.text = text
    this.x = x
  }

  /** Skips blanks and returns the next character, or undefined at the end. */
  peek(): string | undefined {
    while (this.text[this.at] === ' ') this.at++
    return this.text[this.at]
  }

  factor(): number {
    const c = this.peek()
    if (c === 'x') {
      this.at++
      return this.x
    }
    if (c === '(') {
      this.at++
      const value = this.expression()
      this.peek()
      this.at++
      return value
    }
    let value = 0
    while (this.text[this.at] >= '0' && this.text[this.at] <= '9') value = value * 10 + Number(this.text[this.at++])
    return value
  }

  term(): number {
    let value = this.factor()
    while (this.peek() === '*') {
      this.at++
      value = Math.imul(value, this.factor())
    }
    return value
  }

  expression(): number {
    let value = this.term()
    for (let c = this.peek(); c === '+' || c === '-'; c = this.peek()) {
      this.at++
      value = (c === '+' ? value + this.term() : value - this.term()) | 0
    }
    return value
  }
}

export const parse = (seed: number, terms: number, rounds: number) => {
  const text = sheet(new Dice(seed), terms)
  let total = 0
  for (let r = 0; r < rounds; r++) total = (Math.imul(total, 33) + new Parser(text, (seed + r) | 0).expression()) | 0
  return total
}
