import assert from 'node:assert/strict'
import { test } from 'node:test'
import { parse } from '../jobs/parse.mjs'

test('parse gives the known answers', () => {
  assert.equal(parse(1, 50, 2) >>> 0, 0x918887bd)
  assert.equal(parse(9, 50, 2) >>> 0, 0x2f8d9551)
  assert.equal(parse(2026, 50, 2) >>> 0, 0x8cbe556f)
})
