import assert from 'node:assert/strict'
import { test } from 'node:test'
import { life } from '../jobs/life.mjs'

test('life gives the known answers', () => {
  assert.equal(life(1, 16, 4) >>> 0, 0x63ecb126)
  assert.equal(life(9, 16, 4) >>> 0, 0x0d6b5feb)
  assert.equal(life(2026, 16, 4) >>> 0, 0xcf00c721)
})
