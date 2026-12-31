import assert from 'node:assert/strict'
import { test } from 'node:test'
import { digest } from '../jobs/digest.mjs'

test('digest gives the known answers', () => {
  assert.equal(digest(1, 100, 3) >>> 0, 0x096af1d8)
  assert.equal(digest(9, 100, 3) >>> 0, 0x26031f4c)
  assert.equal(digest(2026, 100, 3) >>> 0, 0xe3742221)
})
