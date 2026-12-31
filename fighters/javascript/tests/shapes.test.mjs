import assert from 'node:assert/strict'
import { test } from 'node:test'
import { shapes } from '../jobs/shapes.mjs'

test('shapes gives the known answers', () => {
  assert.equal(shapes(1, 2000) >>> 0, 0xe1c9c808)
  assert.equal(shapes(9, 2000) >>> 0, 0xf7de4a34)
  assert.equal(shapes(2026, 2000) >>> 0, 0x76c67dff)
})
