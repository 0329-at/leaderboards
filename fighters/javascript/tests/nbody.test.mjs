import assert from 'node:assert/strict'
import { test } from 'node:test'
import { nbody } from '../jobs/nbody.mjs'

test('nbody gives the known answers', () => {
  assert.ok(Math.abs((nbody(1, 10) >>> 0) - 0x00347cb1) <= 1)
  assert.ok(Math.abs((nbody(9, 10) >>> 0) - 0x0034cda5) <= 1)
  assert.ok(Math.abs((nbody(2026, 10) >>> 0) - 0x0037d10c) <= 1)
})
