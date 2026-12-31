import assert from 'node:assert/strict'
import { test } from 'node:test'
import { lru } from '../jobs/lru.mjs'

test('lru gives the known answers', () => {
  assert.equal(lru(1, 10, 200) >>> 0, 0xf352ff62)
  assert.equal(lru(9, 10, 200) >>> 0, 0x8b90ff8e)
  assert.equal(lru(2026, 10, 200) >>> 0, 0x72c6d165)
})
