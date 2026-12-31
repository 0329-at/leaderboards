import { BufferAttribute, CapsuleGeometry, ConeGeometry, Group, Mesh, MeshBasicMaterial, SphereGeometry, Vector3 } from 'three'
import type { BufferGeometry, Material } from 'three'
import { mix } from '../lib/color'
import type { Part } from '../lib/types'
import { createCloth } from './cloth'
import type { Cloth } from './cloth'
import { at, horn, slab, solid } from './shapes'
import { STUFF } from './stuff'

export interface Gear { root: Group; cloths: Cloth[]; tick: (time: number) => void }
/** How thick the box is. */
export const DEEP = 0.62

/** A plain ball, or a steamed bun: flat below, and gathered at the top into folds that twist together. */
function ball({ wide = 50, tall = 50, deep = wide, folds = 0 }: Part) {
  const g = new SphereGeometry(0.5, folds ? folds * 20 : 48, folds ? 72 : 24)
  const spots = g.attributes.position!
  const p = new Vector3()
  const shade = new Float32Array(spots.count * 3).fill(1)
  for (let i = 0; i < spots.count; i++) {
    p.fromBufferAttribute(spots, i)
    if (folds) {
      const y = p.y * 2
      const up = Math.min(1, Math.max(0, (y - 0.1) / 0.75))
      const top = up * up * (3 - 2 * up)
      // Round between two folds and sharp in them.
      const ridge = Math.abs(Math.sin((Math.atan2(p.z, p.x) * folds) / 2 + top * 2.4)) ** 0.55
      const fold = 1 - 0.24 * top * (1 - ridge)
      p.x *= fold
      p.z *= fold
      p.y = (y < 0 ? y * 0.62 : y * (1 - 0.1 * top * (1 - ridge)) + 0.2 * Math.max(0, (y - 0.93) / 0.07)) / 2
      shade.fill(1 - 0.5 * top * (1 - ridge) ** 1.4, i * 3, i * 3 + 3)
      shade[i * 3 + 2]! *= 1 - 0.25 * top * (1 - ridge)
    }
    spots.setXYZ(i, p.x * wide / 100, p.y * tall / 100, p.z * deep / 100)
  }
  g.setAttribute('color', new BufferAttribute(shade, 3))
  g.computeVertexNormals()
  return g
}

/** One maker per kind of part, around the part's own middle. The kinds and their fields are checked in engine/roster.py. */
const SHAPES: Partial<Record<string, (p: Part) => BufferGeometry>> = {
  horn: ({ points = [], thick = 10 }) => horn(points.map(([x, y]) => at(x!, y!)), thick / 100),
  cone: ({ wide = 20, tall = 40 }) => new ConeGeometry(wide / 200, tall / 100, 18),
  ball,
  band: ({ tall = 15, out = 3.5 }) => slab(1.2 + out / 50, tall / 100, tall / 222, DEEP + out / 50, tall / 250),
  bar: ({ wide = 40, tall = 5 }) => slab(wide / 100, tall / 100, tall / 210, 0.03, 0.01),
  tank: ({ wide = 30, tall = 80 }) => new CapsuleGeometry(wide / 200, Math.max(0.01, (tall - wide) / 100), 6, 18),
  panel: ({ path = '', size = 1, at: [x, y] = [100, 80] }) => solid(path, { scale: size / 100, depth: 0.05, bevel: 0.012 }).translate(-x! * size / 100, y! * size / 100, 0),
}
const MOVES: Partial<Record<string, (o: Group, time: number, n: number) => void>> = {
  flap: (o, time) => { o.rotation.y = 0.35 + Math.sin(time * 3.2) * 0.32 },
  slide: (o, time) => { o.position.x += Math.sin(time * 1.7) * 0.08 },
  burn: (o, time, n) => { o.scale.y = 1 + 0.35 * Math.sin(time * 31 + n * 2) },
}

/** Builds what a skin wears from its parts. `body` is the logo, facing right. */
export function createGear(parts: Part[] = [], color: string, body: Group): Gear {
  const root = new Group()
  const cloths: Cloth[] = []
  const moving: { hinge: Group; home: Vector3; act: (o: Group, time: number, n: number) => void }[] = []
  const paints: Partial<Record<string, (c: string) => Material>> & { own: (c: string) => Material } = {
    own: (c) => STUFF.vinyl(c),
    // Dough is soft, and darker inside its folds.
    dough: (c) => STUFF.cloth(mix(c, '#8a5a24', 0.14), { vertexColors: true, sheen: 0.2 }),
    dark: (c) => STUFF.vinyl(mix(c, '#000000', 0.55)),
    glow: (c) => {
      const m = new MeshBasicMaterial({ color: c })
      m.color.multiplyScalar(2.1)
      return m
    },
  }
  const made = new Map<string, Material>()
  for (const p of parts) {
    const own = p.color ?? color
    const out = (p.out ?? 0) / 100
    const z = p.side === 'back' ? -DEEP / 2 - out : p.side === 'front' ? DEEP / 2 + out : p.part === 'band' ? 0 : out
    if (p.part === 'cloth') {
      const pins = p.pins!.map(([x, y]) => at(x!, y!, z)) as [Vector3, Vector3]
      const wide = pins[0].distanceTo(pins[1]) > 0.5
      cloths.push(createCloth(body, { pins, length: p.long! / 100, color: own, cols: wide ? 9 : 4, rows: wide ? 11 : 9, flare: p.flare, wind: new Vector3(...(p.wind ?? [0, 0, 0])) }))
      continue
    }
    const paint = p.folds ? 'dough' : p.paint ?? 'own'
    const key = `${paint}${own}`
    if (!made.has(key)) made.set(key, (paints[paint] ?? paints.own)(own))
    const shape = SHAPES[p.part]?.(p)
    if (!shape) continue
    for (const side of p.pair ? [1, -1] : [1]) {
      const mirror = new Group()
      mirror.scale.x = side
      const hinge = new Group()
      if (p.part !== 'horn') hinge.position.copy(at(p.at![0]!, p.at![1]!, z))
      hinge.rotation.z = -(p.lean ?? 0) * Math.PI / 180
      hinge.add(new Mesh(shape, made.get(key)))
      mirror.add(hinge)
      root.add(mirror)
      const act = MOVES[p.move ?? '']
      if (act) moving.push({ hinge, home: hinge.position.clone(), act })
    }
  }
  return {
    root, cloths,
    tick(time) {
      moving.forEach(({ hinge, home, act }, n) => {
        hinge.position.copy(home)
        act(hinge, time, n)
      })
    },
  }
}
