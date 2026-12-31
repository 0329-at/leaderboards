import { expect, test } from 'vitest'
import { monogram } from '../src/lib/mark'
import { distance, isLight, kits } from '../src/lib/color'

test('monograms cope with odd names', () => {
  expect([monogram('hd-lang'), monogram('<++>'), monogram('é')]).toEqual(['Hd', '?', 'É'])
})

test('two fighters never share a colour', () => {
  expect(kits('#f0512c', '#00add8')).toEqual(['#f0512c', '#00add8'])
  for (const color of ['#f0512c', '#ffffff', '#000000', '#ecd32a', '#e8e0f0']) {
    const [one, two] = kits(color, color)
    expect(one).toBe(color)
    expect(distance(one, two)).toBeGreaterThan(0.13)
  }
  // Zig stays orange next to JavaScript's yellow.
  expect(kits('#ecd32a', '#f7a41d')[1]).toBe('#ad7314')
  expect([isLight('#ecd32a'), isLight('#c83c1c')]).toEqual([true, false])
})
