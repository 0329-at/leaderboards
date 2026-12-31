import assert from 'node:assert/strict'
import { test } from 'node:test'
import { json } from '../jobs/json.mjs'

test('json gives the known answers', () => {
  assert.equal(json(1, 20) >>> 0, 0xf791ede3)
  assert.equal(json(9, 20) >>> 0, 0x3b2fa895)
  assert.equal(json(2026, 20) >>> 0, 0x23ed4cba)
})
