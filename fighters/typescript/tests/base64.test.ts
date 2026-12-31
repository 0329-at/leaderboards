import assert from 'node:assert/strict'
import { test } from 'node:test'
import { base64 } from '../jobs/base64.ts'

test('base64 gives the known answers', () => {
  assert.equal(base64(1, 100) >>> 0, 0x591991d7)
  assert.equal(base64(9, 100) >>> 0, 0xf282c169)
  assert.equal(base64(2026, 100) >>> 0, 0x0cf7e580)
})
