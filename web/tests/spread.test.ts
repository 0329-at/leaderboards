import { expect, test } from 'vitest'
import { spread } from '../src/lib/spread'

test('marks never cover each other, stay in the box, and stay put when there is room', () => {
  const crowd = Array.from({ length: 40 }, (_, i) => ({ x: 250 + (i % 5), y: 150 + (i % 7) }))
  const marks = spread(crowd, 18, 320, 206)
  marks.forEach((a, i) => {
    expect(a.x >= 9 && a.x <= 311 && a.y >= 9 && a.y <= 197).toBe(true)
    marks.slice(i + 1).forEach((b) => expect(Math.max(Math.abs(a.x - b.x), Math.abs(a.y - b.y))).toBeGreaterThan(17))
  })
  const free = spread([{ x: 50, y: 50 }, { x: 200, y: 100 }], 25, 320, 206)
  expect(free[0]!.x).toBeCloseTo(50, 0)
  expect(free[1]!.y).toBeCloseTo(100, 0)
})
