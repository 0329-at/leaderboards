import assert from 'node:assert/strict'
import { test } from 'node:test'
import { files } from '../jobs/files.ts'

test('files gives the known answers', () => {
  assert.equal(files(1, 20) >>> 0, 0x8540c784)
  assert.equal(files(9, 20) >>> 0, 0x49280aa7)
  assert.equal(files(2026, 20) >>> 0, 0xf8275eee)
})
