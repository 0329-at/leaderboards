import { expect, test } from 'vitest'
import { turn } from '../src/lib/turn'

test('the first one starts right away, and the others get a frame each', async () => {
  const went: string[] = []
  const all = ['a', 'b', 'c'].map((name) => turn().then(() => went.push(name)))
  await all[0]
  await Promise.resolve()
  expect(went).toEqual(['a'])
  await new Promise((r) => requestAnimationFrame(r))
  await Promise.all(all)
  expect(went).toEqual(['a', 'b', 'c'])
})
