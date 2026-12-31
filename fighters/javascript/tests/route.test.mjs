import assert from 'node:assert/strict'
import { test } from 'node:test'
import { route } from '../jobs/route.mjs'

test('route gives the known answers', () => {
  assert.equal(route(1, 50) >>> 0, 0x0121baa8)
  assert.equal(route(9, 50) >>> 0, 0x40d3c8e8)
  assert.equal(route(2026, 50) >>> 0, 0x5f766293)
})
