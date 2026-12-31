import assert from 'node:assert/strict'
import { test } from 'node:test'
import { markdown } from '../jobs/markdown.mjs'

test('markdown gives the known answers', () => {
  assert.equal(markdown(1, 40) >>> 0, 0xadd0e289)
  assert.equal(markdown(9, 40) >>> 0, 0xcea4829b)
  assert.equal(markdown(2026, 40) >>> 0, 0x2030048c)
})
