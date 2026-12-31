import assert from 'node:assert/strict'
import { test } from 'node:test'
import { snapshots } from '../jobs/snapshots.mjs'

test('snapshots gives the known answers', () => {
  assert.equal(snapshots(1, 50) >>> 0, 0xe171b969)
  assert.equal(snapshots(9, 50) >>> 0, 0x099ec980)
  assert.equal(snapshots(2026, 50) >>> 0, 0x1c7081bd)
})
