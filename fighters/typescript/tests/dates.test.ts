import assert from 'node:assert/strict'
import { test } from 'node:test'
import { dates } from '../jobs/dates.ts'

test('dates gives the known answers', () => {
  assert.equal(dates(1, 20) >>> 0, 0xcf77366d)
  assert.equal(dates(9, 20) >>> 0, 0x10e41e19)
  assert.equal(dates(2026, 20) >>> 0, 0x02a64521)
})
