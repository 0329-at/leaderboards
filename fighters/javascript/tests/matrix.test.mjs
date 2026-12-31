import assert from 'node:assert/strict'
import { test } from 'node:test'
import { matrix } from '../jobs/matrix.mjs'

test('matrix gives the known answers', () => {
  assert.equal(matrix(1, 8) >>> 0, 0x1937b450)
  assert.equal(matrix(9, 8) >>> 0, 0x3716b440)
  assert.equal(matrix(2026, 8) >>> 0, 0x26c7cb53)
})
