import { expect, test } from 'vitest'
import { moveBetween, parse } from '../src/composables/useRoute'
import { load } from '../src/lib/arena'
import { published } from './page'

const data = load(published())

test('addresses mean what they say, and nonsense goes to the arena', () => {
  expect(parse('')).toEqual({ page: 'arena' })
  expect(parse('#/rankings')).toEqual({ page: 'rankings', belt: '' })
  expect(parse('#/rankings/edit-to-answer')).toEqual({ page: 'rankings', belt: 'edit-to-answer' })
  expect(parse('#/fighter/rust')).toEqual({ page: 'fighter', id: 'rust' })
  for (const odd of ['#/fighter', '#/nope/x', '#x', '#/<b>']) expect(parse(odd)).toEqual({ page: 'arena' })
})

test('the move between two pages says where you are going', () => {
  const [a, b] = data.fighters.map((f) => ({ page: 'fighter' as const, id: f.id }))
  const rankings = parse('#/rankings')
  expect(moveBetween(data, rankings, a!)).toBe('enter')
  expect(moveBetween(data, a!, rankings)).toBe('leave')
  expect(moveBetween(data, a!, b!)).toBe('next')
  expect(moveBetween(data, b!, a!)).toBe('prev')
  expect(moveBetween(data, rankings, parse('#/'))).toBe('ring')
  expect(moveBetween(data, rankings, parse('#/rankings/startup'))).toBe('sort')
})
