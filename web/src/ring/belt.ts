import { CapsuleGeometry, CanvasTexture, Color, DoubleSide, ExtrudeGeometry, Group, IcosahedronGeometry, Mesh, MeshBasicMaterial, MeshPhysicalMaterial, PlaneGeometry, Shape, SphereGeometry, TorusGeometry } from 'three'
import type { BufferGeometry, Material, Texture } from 'three'
import { once, pack } from './keep'
import type { Put } from './keep'
import { markPaint, markParts, monogram } from '../lib/mark'
import { mix } from '../lib/color'
import type { Fighter } from '../lib/types'
import { paint } from './paint'
import { pillow, printed, slab, solid } from './shapes'
import { STUFF, onTop } from './stuff'

/** The belt lies around a waist this wide. */
const WAIST = 2.7
const LONG = 1.98

/** Bends something flat around the waist, its light included. */
function bend(g: BufferGeometry) {
  const [spots, faces] = [g.attributes.position!, g.attributes.normal!]
  for (let i = 0; i < spots.count; i++) {
    const a = spots.getX(i) / WAIST
    const [s, c, r] = [Math.sin(a), Math.cos(a), WAIST + spots.getZ(i)]
    spots.setXYZ(i, r * s, spots.getY(i), r * c - WAIST)
    const [x, z] = [faces.getX(i), faces.getZ(i)]
    faces.setXYZ(i, x * c + z * s, faces.getY(i), z * c - x * s)
  }
  return g
}
/** Half the height of the strap at x. */
const half = (x: number) => 0.4 - 0.1 * (Math.abs(x) / LONG) ** 1.6

function strap() {
  const s = new Shape()
  const n = 60
  const xs = Array.from({ length: n + 1 }, (_, i) => -LONG + (2 * LONG * i) / n)
  s.moveTo(xs[0]!, -half(xs[0]!))
  for (const x of xs.slice(1)) s.lineTo(x, -half(x))
  for (const x of xs.toReversed()) s.lineTo(x, half(x))
  return bend(new ExtrudeGeometry(s, { depth: 0.05, bevelEnabled: true, bevelSize: 0.025, bevelThickness: 0.025, bevelSegments: 4 }).translate(0, 0, -0.05))
}
/** A disc with waves around its edge. */
function flower(r: number, wave: number, petals: number, depth: number, bevel: number) {
  const s = new Shape()
  for (let i = 0; i <= 240; i++) {
    const a = (i / 240) * Math.PI * 2
    const q = r + wave * Math.abs(Math.cos((a * petals) / 2)) - wave
    if (i) s.lineTo(Math.cos(a) * q, Math.sin(a) * q)
    else s.moveTo(q, 0)
  }
  return new ExtrudeGeometry(s, { depth, bevelEnabled: true, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 5 })
}
const SHIELD = 'M12 1.500C15.500 3.500 19 4 22 3.500V14C22 19 17 21.500 12 23C7 21.500 2 19 2 14V3.500C5 4 8.500 3.500 12 1.500Z'
const STAR = 'M12 1L14.82 8.12L22.46 8.6L16.57 13.48L18.47 20.9L12 16.8L5.53 20.9L7.43 13.48L1.54 8.6L9.18 8.12z'

/** How far the big plate stands out. */
const RISE = 0.06
/** A spot on the strap, facing outwards. */
function spot(x: number, lift = 0) {
  const g = new Group()
  const a = x / WAIST
  g.position.set((WAIST + lift) * Math.sin(a), 0, (WAIST + lift) * Math.cos(a) - WAIST)
  g.rotation.y = a
  return g
}
/** The big plate, or a thing that lies on it. */
function plate() {
  const g = new Group()
  g.position.z = RISE
  return g
}
type Stuff = 'gold' | 'deep' | 'hide' | 'thread' | 'gem'
function leather(put: Put<Stuff>) {
  put(strap(), 'hide')
  // Two seams along the edges.
  const stitch = new CapsuleGeometry(0.0085, 0.036, 3, 6)
  for (const s of [-1, 1]) for (let x = -LONG + 0.08; x < LONG - 0.04; x += 0.075) {
    put(stitch, 'thread', [0, s * (half(x) - 0.055), 0], spot(x, 0.028)).rotation.z = Math.PI / 2
  }
}
function plates(put: Put<Stuff>) {
  for (const s of [-1, 1]) {
    // The second plate, and the studs behind it.
    const side = spot(s * 1.08, 0.03)
    put(solid(SHIELD, { scale: 0.034, depth: 0.05, bevel: 0.02 }).center(), 'gold', [0, 0, 0.02], side)
    put(solid(SHIELD, { scale: 0.026, depth: 0.03, bevel: 0.01 }).center(), 'deep', [0, 0, 0.05], side)
    put(solid(STAR, { scale: 0.0155, depth: 0.05, bevel: 0.014 }).center(), 'gold', [0, 0.01, 0.085], side)
    const small = spot(s * 1.6, 0.02)
    put(slab(0.24, 0.5, 0.07, 0.07, 0.025), 'gold', [0, 0, 0.02], small)
    put(new IcosahedronGeometry(0.062, 0), 'gem', [0, 0, 0.07], small).scale.z = 0.7
    for (const y of [-0.17, 0.17]) put(new SphereGeometry(0.022, 12, 8), 'deep', [0, y, 0.06], small)
  }

  // The big plate: a flower of gold, with room for the champion in the middle.
  const main = plate()
  put(flower(0.74, 0.05, 20, 0.06, 0.03), 'gold', [0, 0, 0], main)
  put(flower(0.63, 0, 1, 0.02, 0.012), 'deep', [0, 0, 0.08], main)
  put(new TorusGeometry(0.635, 0.026, 12, 96), 'gold', [0, 0, 0.115], main)
  const crest = put(solid(STAR, { scale: 0.017, depth: 0.07, bevel: 0.02 }).center(), 'gold', [0, 0.72, 0.13], main)
  crest.rotation.x = -0.15
  put(new IcosahedronGeometry(0.075, 0), 'gem', [0, -0.69, 0.12], main).scale.z = 0.7
}
/** A string of beads, and laurels. */
function laurels(put: Put<Stuff>) {
  const main = plate()
  const bead = new SphereGeometry(0.0195, 12, 8)
  for (let i = 0; i < 44; i++) {
    const a = (i / 44) * Math.PI * 2
    put(bead, 'gold', [Math.cos(a) * 0.683, Math.sin(a) * 0.683, 0.095], main)
  }
  const laurel = new SphereGeometry(1, 14, 10)
  for (const s of [-1, 1]) for (let i = 0; i < 9; i++) {
    const a = -Math.PI / 2 + s * (0.32 + i * 0.262)
    for (const k of [-1, 1]) {
      const leaf = put(laurel, 'gold', [Math.cos(a) * (0.53 + k * 0.034), Math.sin(a) * (0.53 + k * 0.034), 0.125], main)
      leaf.scale.set(0.066, 0.023, 0.02)
      leaf.rotation.z = a + s * (Math.PI / 2 - k * 0.5)
    }
  }
}
/** Everything that is the same on every belt. */
const PIECES = { leather, plates, laurels }
const pieces = (stuff: Record<Stuff, Material>) => Object.entries(PIECES).map(([name, make]) => () => pack(name, stuff, make))
/** Like readyMade in body.ts: the slow part of the first belt, one piece at a time. */
export async function beltParts(pause: () => Promise<void> | void) {
  const any = new MeshBasicMaterial()
  for (const make of pieces({ gold: any, deep: any, hide: any, thread: any, gem: any })) {
    await pause()
    make()
  }
  await pause()
}

export interface BeltSpec {
  holder: Fighter | null
  /** Who wants it, while nobody has it. */
  rivals: Fighter[]
}

/** A championship belt. The holder's logo and colour make it theirs, so there is nothing to draw for a new language. */
export function createBelt({ holder, rivals }: BeltSpec, shine: Texture) {
  const color = holder?.color ?? '#6d6878'
  const gold = new MeshPhysicalMaterial(holder ? { color: '#ffc95c', metalness: 1, roughness: 0.27, envMap: shine, envMapIntensity: 1.5 } : { color: '#8d889c', metalness: 0.9, roughness: 0.45, envMap: shine })
  const deep = new MeshPhysicalMaterial(holder ? { color: '#c9801c', metalness: 1, roughness: 0.4, envMap: shine, envMapIntensity: 1.1 } : { color: '#4b4759', metalness: 0.9, roughness: 0.55, envMap: shine })
  const hide = STUFF.leather(mix(color, '#0c0a14', holder ? 0.42 : 0.72), { bumpScale: 1.2 })
  const thread = STUFF.cloth(mix(color, '#fff1c8', 0.6))
  const gem = new MeshPhysicalMaterial({ color, roughness: 0.08, clearcoat: 1, emissive: new Color(color), emissiveIntensity: holder ? 0.5 : 0.05, flatShading: true })

  const root = new Group().add(...pieces({ gold, deep, hide, thread, gem }).map((make) => make()))
  root.traverse((o) => { if (o instanceof Mesh) o.castShadow = o.receiveShadow = true })
  const main = plate()
  root.add(main)
  const put = (g: BufferGeometry, m: Material, x = 0, y = 0, z = 0) => {
    const mesh = new Mesh(g, m)
    mesh.position.set(x, y, z)
    mesh.castShadow = mesh.receiveShadow = true
    main.add(mesh)
    return mesh
  }
  /** The champion's own box, set into the gold. */
  const seat = (f: Fighter, x: number, size: number) => {
    const { tile, ink } = markPaint(f)
    put(once(`rim${size}`, () => pillow(size * 1.12, size * 1.12, 0.12, 6, 4.6)), gold, x, 0, 0.1)
    put(once(`seat${size}`, () => pillow(size, size, 0.16, 7, 4.6)), STUFF.print(tile, { clearcoat: 0.8, clearcoatRoughness: 0.2 }), x, 0, 0.13)
    const z = 0.2125
    if (f.logo) markParts(f).forEach(([color, path], n) => { put(printed(path, size * 0.64), STUFF.print(color, { clearcoat: 0.8, clearcoatRoughness: 0.2, ...onTop(n) }), x, 0, z).castShadow = false })
    else words(monogram(f.name), ink, x, z, size)
  }
  function words(text: string, ink: string, x: number, z: number, size: number) {
    const map: CanvasTexture = paint(256, 256, (c) => {
      c.fillStyle = ink
      c.font = '900 150px "Saira Variable", Saira, sans-serif'
      c.textAlign = 'center'
      c.textBaseline = 'middle'
      c.fillText(text, 128, 138)
    })
    put(new PlaneGeometry(size, size), new MeshBasicMaterial({ map, transparent: true, side: DoubleSide }), x, 0, z).castShadow = false
  }
  if (holder) seat(holder, 0, 0.66)
  else if (rivals.length === 2) rivals.forEach((f, n) => seat(f, n ? 0.235 : -0.235, 0.4))
  else {
    put(once('nobody', () => pillow(0.66, 0.66, 0.14, 7, 4.6)), hide, 0, 0, 0.12)
    words('?', '#c9c3d6', 0, 0.2, 0.6)
  }
  return root
}
