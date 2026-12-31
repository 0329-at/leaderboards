import { Group, Mesh, Texture, Vector3 } from 'three'
import { expect, test } from 'vitest'
import { sample } from '../src/motion/clip'
import type { Clip, Pose } from '../src/motion/clip'
import { BIZARRE, DEFEATS, ENTRANCES, VICTORIES, WORDS } from '../src/motion/moves'
import { createBody } from '../src/ring/body'
import { DEEP } from '../src/ring/gear'
import { SOLE } from '../src/ring/stance'
import { load } from '../src/lib/arena'
import { published } from './page'

const fighter = load(published()).fighters[0]!
const scene = new Group()
const bodies = [0, 1].map((n) => createBody(scene, n as 0 | 1, fighter, '#4488cc', new Texture()))

/** Heel and toe of both feet, back foot first, in the world. */
function feet(n: number, p: Pose) {
  const body = bodies[n]!
  body.place(0)
  body.pose(p, 1)
  scene.updateMatrixWorld(true)
  return body.boots.map((b) => [-0.13, 0.24].map((x) => b.localToWorld(new Vector3(x, SOLE, 0)).y))
}
const all: [string, Clip][] = [
  ...Object.entries(WORDS), ...Object.entries(ENTRANCES),
  ...Object.entries(VICTORIES).flatMap(([k, e]): [string, Clip][] => Object.entries(e).map(([part, c]) => [`${k} ${part}`, c as Clip])),
  ...Object.entries(BIZARRE).flatMap(([k, e]): [string, Clip][] => Object.entries(e).map(([part, c]) => [`${k} ${part}`, c as Clip])),
  ...Object.entries(DEFEATS).flatMap(([k, e]): [string, Clip][] => Object.entries(e).map(([part, c]) => [`${k} ${part}`, c as Clip])),
]

test('whoever leans keeps both soles flat on the floor', () => {
  for (const n of [0, 1]) for (const lean of [-24, -14, -6, 0, 6, 14, 24]) for (const pose of [{ lean }, { lean, tf: -20, tb: 14 }, { lean, uf: -80, ub: 40 }, { lean, y: -1 }, { rot: lean / 2 }]) {
    for (const foot of feet(n, pose)) for (const y of foot) expect(y, JSON.stringify([n, pose, foot])).toBeCloseTo(0, 1.3)
  }
})

/** The lowest point of anything on a fighter: every corner of every part, not only the ones the code looks at. */
function lowest(n: number, p: Pose) {
  bodies[n]!.place(0)
  bodies[n]!.pose(p, 1)
  scene.updateMatrixWorld(true)
  const v = new Vector3()
  let low = Infinity
  for (const part of bodies[n]!.parts) part.traverse((o) => {
    if (!(o instanceof Mesh)) return
    const at = o.geometry.getAttribute('position')
    for (let i = 0; i < at.count; i += 3) low = Math.min(low, v.fromBufferAttribute(at, i).applyMatrix4(o.matrixWorld).y)
  })
  return low
}

test('no part of anybody goes through the floor, and whoever is down touches it', () => {
  const wrong: string[] = []
  for (const [name, clip] of all) {
    for (let ms = 0; ms <= clip.ms; ms += 48) {
      const p = sample(clip, ms)
      // It comes up through the floor.
      if (name === 'elevator') continue
      const low = lowest(0, p)
      if (low < -0.04) wrong.push(`${name} at ${ms}: ${low.toFixed(2)} below`)
      if ((p.y ?? 0) <= 0 && low > 0.05) wrong.push(`${name} at ${ms}: ${low.toFixed(2)} above`)
    }
  }
  expect(wrong).toEqual([])
})

test('legs move smoothly: no foot jumps from one place to another', () => {
  for (const [name, clip] of all) {
    let before: Vector3[] | null = null
    for (let ms = 0; ms <= clip.ms; ms += 2) {
      // Some moves blink across the ring. Only what the legs do counts here.
      const p = { ...sample(clip, ms), x: 0 }
      feet(0, p)
      const now = bodies[0]!.boots.map((b) => b.getWorldPosition(new Vector3()))
      // A clip may begin somewhere else on purpose.
      if (before && ms > 2) now.forEach((v, i) => expect(v.distanceTo(before![i]!), `${name} at ${ms}`).toBeLessThan(0.28))
      before = now
    }
  }
})

test('no hand goes through the body', () => {
  const at = new Vector3()
  const worst: Record<string, number> = {}
  for (const [name, clip] of all) {
    for (let ms = 0; ms <= clip.ms; ms += 24) {
      const p = sample(clip, ms)
      bodies[0]!.pose(p, 1)
      scene.updateMatrixWorld(true)
      const [core, , , ...fists] = bodies[0]!.parts
      for (const fist of fists) {
        // The middle of the glove, seen from the box: 0.62 wide, 0.61 tall.
        core!.worldToLocal(at.setFromMatrixPosition(fist!.matrixWorld)).sub(new Vector3(0, 1.14, 0))
        const deep = Math.min(0.62 - Math.abs(at.x), 0.61 - Math.abs(at.y), DEEP / 2 - Math.abs(at.z))
        if (deep > 0.02) worst[name] = Math.max(worst[name] ?? 0, deep)
      }
    }
  }
  expect(worst).toEqual({})
})

test('a body moves along when its place changes, without waiting for a new pose', () => {
  const body = bodies[0]!
  body.pose({}, 1)
  scene.updateMatrixWorld(true)
  const was = new Vector3().setFromMatrixPosition(body.parts[0]!.matrixWorld).x
  body.place(-2)
  scene.updateMatrixWorld(true)
  expect(new Vector3().setFromMatrixPosition(body.parts[0]!.matrixWorld).x - was).toBeCloseTo(-2)
  body.place(0)
})
