import { expect, test } from 'vitest'
import { along, swing } from '../src/lib/radar'

test('the light takes the short way round, and never spins back at the end of a lap', () => {
  let at = 0
  for (const axis of [1, 2, 3, 4, 5, 0]) {
    const next = swing(at, axis)
    expect(next - at).toBe(60)
    at = next
  }
  expect(swing(360, 5)).toBe(300)
})

test('the rider follows the outline, not the axes', () => {
  const shape = [1, 0.5, 0.5, 0.5, 0.5, 1]
  expect(along(shape, 0)).toBe(1)
  expect(along(shape, 60)).toBeCloseTo(0.5)
  expect(along(shape, -60)).toBeCloseTo(1)
  expect(along(shape, -30)).toBeCloseTo(Math.cos(Math.PI / 6))
  expect(along([1, 0, 0, 0, 0, 1], 60)).toBe(0)
})
