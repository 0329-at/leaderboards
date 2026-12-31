import assert from 'node:assert/strict'
import { test } from 'node:test'
import { mix } from '../jobs/mix.mjs'

test('mix gives the known answers', () => {
  assert.equal(mix(1, 50) >>> 0, 0x18d7f22c)
  assert.equal(mix(9, 50) >>> 0, 0xa3033a3c)
  assert.equal(mix(2026, 50) >>> 0, 0x8ba33c0d)
})
