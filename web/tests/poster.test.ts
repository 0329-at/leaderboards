import { expect, test } from 'vitest'
import { address, record, tally, wrap } from '../src/lib/poster'

/** Every letter is one wide. */
const pen = { measureText: (s: string) => ({ width: s.length }) as TextMetrics }

test('long text breaks between words, and what does not fit ends in dots', () => {
  expect(wrap(pen, 'Compiled to machine code', 12, 3)).toEqual(['Compiled to', 'machine code'])
  expect(wrap(pen, 'Compiled to machine code by QBE', 12, 2)).toEqual(['Compiled to', 'machine cod…'])
  expect(wrap(pen, 'Runs (on LLVM) fast.', 9, 3)).toEqual(['Runs (on', 'LLVM)', 'fast.'])
  expect(wrap(pen, '', 9, 3)).toEqual([''])
})

test('a poster names the site it came from, and never a private address', () => {
  const at = (url: string) => address(new URL(url) as unknown as Location)
  expect(at('https://compilerbench.github.io/leaderboards/?p1=c#/fighter/c')).toBe('compilerbench.github.io/leaderboards')
  expect(at('https://example.org/index.html')).toBe('example.org')
  expect(at('http://localhost:4173/')).toBe('')
  expect(at('http://127.0.0.1:4173/')).toBe('')
  expect(at('file:///home/somebody/docs/index.html')).toBe('')
})

test('one mark per bout, and draws are only mentioned when there are some', () => {
  expect(record({ wins: 2, draws: 1, losses: 1 })).toEqual(['won', 'won', 'drawn', 'lost'])
  expect(tally({ wins: 14, draws: 0, losses: 0 })).toEqual([['page.won', 14], ['page.lost', 0]])
  expect(tally({ wins: 1, draws: 2, losses: 0 })).toHaveLength(3)
})
