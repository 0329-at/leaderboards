import assert from 'node:assert/strict'
import { test } from 'node:test'
import { words } from '../jobs/words.mjs'

test('words gives the known answers', () => {
  assert.equal(words(1, 100) >>> 0, 0x2cf3dbba)
  assert.equal(words(9, 100) >>> 0, 0xb3284208)
  assert.equal(words(2026, 100) >>> 0, 0xd96834a6)
})
