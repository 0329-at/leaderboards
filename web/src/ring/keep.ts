import { Group, Mesh } from 'three'
import type { BufferGeometry, Material } from 'three'
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js'

/** Everybody has the same gloves, boots and arms. Shapes like that are built once and shared by every ring and booth. */
const kept = new Map<string, BufferGeometry>()
export function once(name: string, make: () => BufferGeometry): BufferGeometry {
  let g = kept.get(name)
  if (!g) {
    g = make()
    g.userData.kept = true
    kept.set(name, g)
  }
  return g
}
/** Frees a shape, unless others wear it too. */
export function scrap(g: BufferGeometry) { if (!g.userData.kept) g.dispose() }
/** For a renderer that stops: a shape remembers everybody who ever drew it. The others put it back on the graphics card with their next picture. */
export const release = () => kept.forEach((g) => g.dispose())

/** Several shapes as one. Some have lists of corners and some don't, so the others get one. */
export function join(list: BufferGeometry[]): BufferGeometry {
  if (list.some((g) => g.index)) for (const g of list) if (!g.index) g.setIndex(Array.from({ length: g.attributes.position!.count }, (_, i) => i))
  const all = mergeGeometries(list)
  if (!all) throw new Error('These shapes do not fit together.')
  return all
}

/** Puts a part in its place. `line` is for the pen, see cel.ts. */
export type Put<K extends string> = (g: BufferGeometry, stuff: K, at?: [number, number, number], to?: Group, line?: number) => Mesh
interface Lump { name: string; stuff: string; line?: number }
const packs = new Map<string, Lump[]>()

/** A thing made of many parts, as few meshes as it has materials. The parts are only put together the first time. */
export function pack<K extends string>(name: string, stuff: Record<K, Material>, build: (put: Put<K>) => void): Group {
  let lumps = packs.get(name)
  if (!lumps) {
    const home = new Group()
    const bins = new Map<string, Lump & { meshes: Mesh[] }>()
    build((g, of, at = [0, 0, 0], to = home, line) => {
      const mesh = new Mesh(g)
      mesh.position.set(...at)
      if (to !== home && !to.parent) home.add(to)
      to.add(mesh)
      const id = `${name} ${of} ${line ?? ''}`
      if (!bins.has(id)) bins.set(id, { name: id, stuff: of, line, meshes: [] })
      bins.get(id)!.meshes.push(mesh)
      return mesh
    })
    home.updateMatrixWorld()
    lumps = [...bins.values()].map(({ meshes, ...lump }) => {
      once(lump.name, () => join(meshes.map((m) => m.geometry.clone().applyMatrix4(m.matrixWorld))))
      return lump
    })
    packs.set(name, lumps)
  }
  const root = new Group()
  root.userData.pack = name
  for (const { name: id, stuff: of, line } of lumps) {
    const mesh = new Mesh(kept.get(id)!, stuff[of as K])
    if (line !== undefined) mesh.userData.line = line
    root.add(mesh)
  }
  return root
}
