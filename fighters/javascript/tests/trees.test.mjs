import assert from 'node:assert/strict'
import { test } from 'node:test'
import { trees } from '../jobs/trees.mjs'

test('trees gives the known answers', () => {
  assert.equal(trees(1, 4, 2) >>> 0, 0x1675ebf7)
  assert.equal(trees(9, 4, 2) >>> 0, 0x176ad8af)
  assert.equal(trees(2026, 4, 2) >>> 0, 0xa72148fc)
})
