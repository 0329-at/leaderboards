import assert from 'node:assert/strict'
import { test } from 'node:test'
import { sieve } from '../jobs/sieve.mjs'

test('sieve gives the known answers', () => {
  assert.equal(sieve(1, 1000) >>> 0, 0x0e64703d)
  assert.equal(sieve(9, 1000) >>> 0, 0xbe299b54)
  assert.equal(sieve(2026, 1000) >>> 0, 0x6be20e43)
})
