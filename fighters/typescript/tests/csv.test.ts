import assert from 'node:assert/strict'
import { test } from 'node:test'
import { csv } from '../jobs/csv.ts'

test('csv gives the known answers', () => {
  assert.equal(csv(1, 20) >>> 0, 0x1ab336bb)
  assert.equal(csv(9, 20) >>> 0, 0x0bbafe57)
  assert.equal(csv(2026, 20) >>> 0, 0x17b9509d)
})
