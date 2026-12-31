import assert from 'node:assert/strict'
import { test } from 'node:test'
import { regex } from '../jobs/regex.mjs'

test('regex gives the known answers', () => {
  assert.equal(regex(1, 50) >>> 0, 0x87205c18)
  assert.equal(regex(9, 50) >>> 0, 0x6b5d1a4e)
  assert.equal(regex(2026, 50) >>> 0, 0x09eb6b7f)
})
