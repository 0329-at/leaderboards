import { Dice } from './kit.ts'

const step = (grid: Uint8Array[]) => {
  const size = grid.length
  return grid.map((row, y) => {
    const above = grid[(y + size - 1) % size]
    const below = grid[(y + 1) % size]
    const line = new Uint8Array(size)
    for (let x = 0; x < size; x++) {
      const left = x ? x - 1 : size - 1
      const right = x + 1 < size ? x + 1 : 0
      const near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right]
      line[x] = near === 3 || (near === 2 && row[x]) ? 1 : 0
    }
    return line
  })
}

export const life = (seed: number, size: number, rounds: number) => {
  const dice = new Dice(seed)
  let grid = Array.from({ length: size }, () => Uint8Array.from({ length: size }, () => (dice.roll() >>> 30 === 0 ? 1 : 0)))
  for (let r = 0; r < rounds; r++) grid = step(grid)
  let total = 0
  for (const row of grid) for (const cell of row) total = (Math.imul(total, 31) + cell) | 0
  return total
}
