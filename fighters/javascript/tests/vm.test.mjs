import assert from 'node:assert/strict'
import { test } from 'node:test'
import { vm } from '../jobs/vm.mjs'

test('vm gives the known answers', () => {
  assert.equal(vm(1, 50) >>> 0, 0xdda98940)
  assert.equal(vm(9, 50) >>> 0, 0x7d1037e7)
  assert.equal(vm(2026, 50) >>> 0, 0x65ab6881)
})
