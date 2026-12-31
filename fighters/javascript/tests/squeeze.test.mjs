import assert from 'node:assert/strict'
import { test } from 'node:test'
import { squeeze } from '../jobs/squeeze.mjs'

test('squeeze gives the known answers', () => {
  assert.equal(squeeze(1, 200) >>> 0, 0x49bb9b88)
  assert.equal(squeeze(9, 200) >>> 0, 0x5bc7375a)
  assert.equal(squeeze(2026, 200) >>> 0, 0x42df79ba)
})
