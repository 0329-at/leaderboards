import assert from 'node:assert/strict'
import { test } from 'node:test'
import { bigint } from '../jobs/bigint.mjs'

test('bigint gives the known answers', () => {
  assert.equal(bigint(1, 5, 2) >>> 0, 0xb8b10f3d)
  assert.equal(bigint(9, 5, 2) >>> 0, 0x0821646c)
  assert.equal(bigint(2026, 5, 2) >>> 0, 0x9079bbb2)
})
