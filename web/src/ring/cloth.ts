import { BufferAttribute, BufferGeometry, DoubleSide, Mesh, Vector3 } from 'three'
import type { Object3D } from 'three'
import { STUFF } from './stuff'

interface Cut {
  /** Two pins on the body, in its own coordinates. */
  pins: [Vector3, Vector3]
  length: number
  color: string
  cols?: number
  rows?: number
  /** Which way the wind pushes at rest. */
  wind?: Vector3
  /** How much wider the loose end is. */
  flare?: number
}
const down = new Vector3(0, -7, 0)

/** A piece of cloth pinned to a fighter. It hangs, trails behind a dash and settles again. */
export function createCloth(body: Object3D, cut: Cut) {
  const { cols = 5, rows = 9, flare = 1.4, length, pins } = cut
  // The right-hand fighter is mirrored, and so is its wind.
  const wind = (cut.wind ?? new Vector3()).clone()
  wind.x *= Math.sign(body.scale.x)
  const n = cols * rows
  const now = Array.from({ length: n }, () => new Vector3())
  const old = now.map((p) => p.clone())
  const wide = pins[0].distanceTo(pins[1])
  const geometry = new BufferGeometry()
  const spots = new Float32Array(n * 3)
  geometry.setAttribute('position', new BufferAttribute(spots, 3))
  const faces: number[] = []
  for (let r = 0; r < rows - 1; r++) for (let c = 0; c < cols - 1; c++) {
    const i = r * cols + c
    faces.push(i, i + cols, i + 1, i + 1, i + cols, i + cols + 1)
  }
  geometry.setIndex(faces)
  const mesh = new Mesh(geometry, STUFF.cloth(cut.color, { side: DoubleSide }))
  mesh.castShadow = true
  mesh.frustumCulled = false
  const a = new Vector3()
  const b = new Vector3()
  const push = new Vector3()
  let time = Math.random() * 9

  function pin() {
    a.copy(pins[0]).applyMatrix4(body.matrixWorld)
    b.copy(pins[1]).applyMatrix4(body.matrixWorld)
    for (let c = 0; c < cols; c++) now[c]!.lerpVectors(a, b, c / (cols - 1))
  }
  /** Hangs straight down from wherever the fighter is. */
  function drape() {
    pin()
    for (let i = cols; i < n; i++) {
      now[i]!.copy(now[i % cols]!)
      now[i]!.y = Math.max(0.03, now[i]!.y - Math.floor(i / cols) * (length / (rows - 1)))
      now[i]!.addScaledVector(wind, 0.1 * Math.floor(i / cols) / rows)
    }
    now.forEach((p, i) => old[i]!.copy(p))
    write()
  }
  function hold(i: number, j: number, far: number) {
    const p = now[i]!
    const q = now[j]!
    push.subVectors(q, p)
    const d = push.length() || 1e-4
    push.multiplyScalar((d - far) / d / 2)
    // The pins do not give.
    if (i >= cols) p.add(push)
    else q.sub(push)
    if (j >= cols) q.sub(push)
  }
  function write() {
    now.forEach((p, i) => p.toArray(spots, i * 3))
    geometry.attributes.position!.needsUpdate = true
    geometry.computeVertexNormals()
  }
  function step(dt: number) {
    if (!dt) return
    time += dt
    const s = Math.min(dt, 0.034)
    pin()
    // A walk-on can start far away. Do not whip the cloth across the room.
    if (now[0]!.distanceTo(old[0]!) > 2.5) return drape()
    for (let c = 0; c < cols; c++) old[c]!.copy(now[c]!)
    const gust = 0.6 + 0.4 * Math.sin(time * 2.1) + 0.3 * Math.sin(time * 5.3)
    for (let i = cols; i < n; i++) {
      const p = now[i]!
      const o = old[i]!
      push.subVectors(p, o).multiplyScalar(0.965)
      o.copy(p)
      p.add(push).addScaledVector(down, s * s).addScaledVector(wind, gust * s * s)
      p.z += Math.sin(time * 6 + i) * 0.4 * s * s
    }
    for (let k = 0; k < 5; k++) {
      for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
        const i = r * cols + c
        if (r) hold(i - cols, i, length / (rows - 1))
        if (r && c) hold(i - 1, i, (wide / (cols - 1)) * (1 + (flare - 1) * (r / rows)))
      }
    }
    for (let i = cols; i < n; i++) if (now[i]!.y < 0.03) now[i]!.y = 0.03
    write()
  }
  return { mesh, step, drape }
}
export type Cloth = ReturnType<typeof createCloth>
