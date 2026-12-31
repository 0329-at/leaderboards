import assert from 'node:assert/strict'
import { test } from 'node:test'
import { sort } from '../jobs/sort.mjs'

test('sort gives the known answers', () => {
  assert.equal(sort(1, 100) >>> 0, 0x4469fb69)
  assert.equal(sort(9, 100) >>> 0, 0xf1ab87d8)
  assert.equal(sort(2026, 100) >>> 0, 0xd0eca2f6)
})
