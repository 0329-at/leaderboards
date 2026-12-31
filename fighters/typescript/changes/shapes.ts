import { Dice } from './kit.ts'

abstract class Shape {
  state: number

  constructor(state: number) { this.state = state }

  abstract hit(x: number): number
}

class Adder extends Shape {
  hit(x: number) { return (this.state = (this.state + x) | 0) >>> 3 }
}

class Scaler extends Shape {
  hit(x: number) { return (this.state = Math.imul(this.state ^ x, 31)) >>> 5 }
}

class Turner extends Shape {
  hit(x: number) { return (this.state = ((this.state << 5 | this.state >>> 27) + x) | 0) }
}

class Counter extends Shape {
  hit(x: number) { return Math.imul(this.state = (this.state + 1) | 0, x) }
}

class Mixer extends Shape {
  hit(x: number) { return (this.state = (this.state + x) ^ (this.state >>> 7)) >>> 1 }
}

const KINDS = [Adder, Scaler, Turner, Counter, Mixer]

export const shapes = (seed: number, steps: number) => {
  const dice = new Dice(seed)
  const all = Array.from({ length: 1024 }, () => {
    const x = dice.roll()
    return new KINDS[(x >>> 0) % 5](x)
  })
  let { x } = dice
  for (let i = 0; i < steps; i++) x = ((Math.imul(x, 1664525) + 1013904223) | 0) ^ all[(x >>> 12) & 1023].hit(x)
  for (const shape of all) x = (Math.imul(x, 33) + shape.hit(1)) | 0
  return x
}
